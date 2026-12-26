param(
  [ValidateSet('samsung', 'realme')]
  [string]$Phone = 'samsung',
  [int]$Port = 5555
)

$ErrorActionPreference = 'Stop'

$phones = @{
  samsung = @{ Serial = 'RZGYA0LA25E'; Label = 'Samsung' }
  realme  = @{ Serial = '3L368700ERZ00000'; Label = 'Realme' }
}

$targetInfo = $phones[$Phone]
$serial = $targetInfo.Serial
$label = $targetInfo.Label

function Get-ConnectedAdbTargets {
  $lines = & adb devices 2>&1
  if ($LASTEXITCODE -ne 0) {
    throw "adb devices failed: $lines"
  }
  $targets = @()
  foreach ($line in $lines) {
    if ($line -match '^(\S+)\s+device\s*$') {
      $targets += $Matches[1]
    }
  }
  return $targets
}

function Get-DeviceSerial {
  param([string]$DeviceId)
  $out = & adb -s $DeviceId shell getprop ro.serialno 2>$null
  if ($LASTEXITCODE -ne 0) { return '' }
  return ($out | Select-Object -First 1).ToString().Trim()
}

function Get-DeviceWifiIp {
  param([string]$DeviceId)
  $routeOut = & adb -s $DeviceId shell ip -f inet addr show wlan0 2>$null
  foreach ($line in $routeOut) {
    if ($line -match 'inet\s+(\d+\.\d+\.\d+\.\d+)/') {
      return $Matches[1]
    }
  }
  return ''
}

function Resolve-WirelessTarget {
  $targets = Get-ConnectedAdbTargets

  # 1. Reuse an already-connected :$Port TCP target for this phone.
  foreach ($t in $targets) {
    if ($t -match "^\d+\.\d+\.\d+\.\d+:$Port$") {
      if ((Get-DeviceSerial -DeviceId $t) -eq $serial) {
        return $t
      }
    }
  }

  # 2. Find an active mDNS wireless target or USB serial for this phone.
  $seed = $null
  foreach ($t in $targets) {
    if ($t -eq $serial -or $t -like "adb-$serial-*") {
      $seed = $t
      break
    }
    if ((Get-DeviceSerial -DeviceId $t) -eq $serial) {
      $seed = $t
      break
    }
  }

  # 3. Try discovering via adb mdns services if not yet connected.
  if (-not $seed) {
    $mdnsOut = & adb mdns services 2>$null
    foreach ($line in $mdnsOut) {
      if ($line -match "^(adb-$serial-\S+)\s+_adb-tls-connect\._tcp\s+(\S+)") {
        $endpoint = $Matches[2]
        Write-Information "Connecting to $label via mDNS ($endpoint)..." -InformationAction Continue
        & adb connect $endpoint | Out-Null
        Start-Sleep -Seconds 1
        $seed = $endpoint
        break
      }
    }
  }

  if (-not $seed) {
    throw "$label ($serial) is not connected via ADB or mDNS Wireless Debugging. Turn on Wireless Debugging on the phone and try again."
  }

  $ip = Get-DeviceWifiIp -DeviceId $seed
  if (-not $ip) {
    throw "Could not determine Wi-Fi IP (wlan0) for $label ($seed). Ensure Wi-Fi is connected."
  }

  Write-Information "Switching $label ($seed) to tcpip $Port..." -InformationAction Continue
  & adb -s $seed tcpip $Port | Out-Null
  Start-Sleep -Seconds 2

  $tcpTarget = "${ip}:${Port}"
  Write-Information "Connecting to $tcpTarget..." -InformationAction Continue
  $connectOut = & adb connect $tcpTarget 2>&1
  if ($LASTEXITCODE -ne 0) {
    throw "Failed to connect to ${tcpTarget}: $connectOut"
  }

  Start-Sleep -Seconds 1
  $verified = Get-ConnectedAdbTargets
  if ($verified -contains $tcpTarget) {
    return $tcpTarget
  }
  throw "$tcpTarget did not appear as an online ADB device. Output: $connectOut"
}

if (-not (Test-Path '.env.local')) {
  throw 'Missing .env.local in repository root. Create it from .env.example before running.'
}

$deviceTarget = Resolve-WirelessTarget
Write-Output "Launching Sunvine EV on $label ($deviceTarget)..."

& flutter run `
  -d $deviceTarget `
  --dart-define=APP_ENV=development `
  --dart-define-from-file=.env.local

if ($LASTEXITCODE -ne 0) {
  exit $LASTEXITCODE
}
