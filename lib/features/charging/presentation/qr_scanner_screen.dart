import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../app/theme/app_tokens.dart';
import 'qr_scanner_sheets.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({this.initialQrCode, super.key});

  final String? initialQrCode;

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  bool _handled = false;
  bool _torchOn = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialQrCode;
    if (initial != null && initial.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onCodeCaptured(initial.trim());
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openManualEntry() async {
    if (_handled) return;
    setState(() => _handled = true);
    String? pickedCode;
    await showQrManualEntrySheet(context, (code) {
      pickedCode = code;
    });
    if (!mounted) return;
    setState(() => _handled = false);
    if (pickedCode != null && pickedCode!.isNotEmpty) {
      await _onCodeCaptured(pickedCode!);
    }
  }

  Future<void> _onCodeCaptured(String rawCode) async {
    if (_handled) return;
    setState(() => _handled = true);
    await _controller.stop();
    if (!mounted) return;
    await showQrDetectedSheet(context, rawCode);
    if (mounted) {
      setState(() => _handled = false);
      await _controller.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: (capture) {
              final raw = capture.barcodes.firstOrNull?.rawValue;
              if (raw != null && raw.isNotEmpty) {
                _onCodeCaptured(raw);
              }
            },
            errorBuilder: (context, error) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.videocam_off_rounded,
                      color: SunvineColors.primary,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Camera unavailable: ${error.errorCode.name}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: _openManualEntry,
                      child: const Text('Enter Charger Code Manually'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Center(
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                border: Border.all(color: SunvineColors.primary, width: 3),
                borderRadius: BorderRadius.circular(22),
              ),
            ),
          ),
          Positioned(
            top: topPad + 10,
            left: 14,
            right: 14,
            child: Row(
              children: [
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0x99000712),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Scan Charger QR',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0x99000712),
                    foregroundColor: _torchOn
                        ? SunvineColors.primary
                        : Colors.white,
                  ),
                  onPressed: () async {
                    await _controller.toggleTorch();
                    if (mounted) setState(() => _torchOn = !_torchOn);
                  },
                  icon: Icon(
                    _torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0x99000712),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _controller.switchCamera,
                  icon: const Icon(Icons.cameraswitch_rounded),
                ),
              ],
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 32,
            child: Column(
              children: [
                const Text(
                  'Point camera at the Sunvine charger QR sticker',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SunvineColors.primary,
                      foregroundColor: SunvineColors.navy,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          SunvineRadii.button,
                        ),
                      ),
                    ),
                    onPressed: _openManualEntry,
                    icon: const Icon(Icons.keyboard_rounded),
                    label: const Text(
                      'Enter Charger Code / Demo QR',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
