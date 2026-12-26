enum StationStatus { available, busy, offline }

class PrototypeCharger {
  const PrototypeCharger({
    required this.name,
    required this.type,
    required this.powerKw,
    required this.pricePerKwh,
    required this.connectorType,
    required this.lastUsed,
    required this.compatible,
  });

  final String name;
  final String type;
  final String powerKw;
  final String pricePerKwh;
  final String connectorType;
  final String lastUsed;
  final bool compatible;
}

class PrototypeStation {
  const PrototypeStation({
    required this.id,
    required this.name,
    required this.address,
    required this.fullAddress,
    required this.distanceKm,
    required this.connectors,
    required this.status,
    required this.freePorts,
    required this.totalPorts,
    required this.maxKw,
    required this.pricePerKwh,
    required this.etaMinutes,
    required this.open247,
    required this.isSunvineOwned,
    required this.latitude,
    required this.longitude,
    required this.chargers,
    this.logoUrl,
  });

  final String id;
  final String name;
  final String address;
  final String fullAddress;
  final String distanceKm;
  final List<String> connectors;
  final StationStatus status;
  final int freePorts;
  final int totalPorts;
  final int maxKw;
  final String pricePerKwh;
  final int etaMinutes;
  final bool open247;
  final bool isSunvineOwned;
  final double latitude;
  final double longitude;
  final List<PrototypeCharger> chargers;
  final String? logoUrl;

  bool get available => status == StationStatus.available;

  PrototypeStation copyWith({String? distanceKm, int? etaMinutes}) {
    return PrototypeStation(
      id: id,
      name: name,
      address: address,
      fullAddress: fullAddress,
      distanceKm: distanceKm ?? this.distanceKm,
      connectors: connectors,
      status: status,
      freePorts: freePorts,
      totalPorts: totalPorts,
      maxKw: maxKw,
      pricePerKwh: pricePerKwh,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      open247: open247,
      isSunvineOwned: isSunvineOwned,
      latitude: latitude,
      longitude: longitude,
      chargers: chargers,
      logoUrl: logoUrl,
    );
  }
}

const double prototypeUserLat = 22.2950;
const double prototypeUserLng = 70.7850;

const List<PrototypeStation> prototypeStations = [
  PrototypeStation(
    id: 'sv-1',
    name: 'Sunvine Solar Hub — Kalawad Rd',
    address: 'Crystal Mall Parking, Level 1',
    fullAddress: 'Crystal Mall, Kalawad Road, Rajkot, Gujarat 360005, India',
    distanceKm: '1.8km away',
    connectors: ['AC', 'DC'],
    status: StationStatus.available,
    freePorts: 2,
    totalPorts: 4,
    maxKw: 30,
    pricePerKwh: '₹18.50/kWh',
    etaMinutes: 6,
    open247: true,
    isSunvineOwned: true,
    latitude: 22.2889,
    longitude: 70.7745,
    chargers: [
      PrototypeCharger(
        name: 'Sunvine Fast DC 1',
        type: 'DC',
        powerKw: '30kW',
        pricePerKwh: '₹18.50/kWh',
        connectorType: 'CCS-2',
        lastUsed: '18 mins ago',
        compatible: true,
      ),
      PrototypeCharger(
        name: 'Sunvine AC Point 2',
        type: 'AC',
        powerKw: '7kW',
        pricePerKwh: '₹14.00/kWh',
        connectorType: 'Type-2',
        lastUsed: '2 hours ago',
        compatible: false,
      ),
    ],
  ),
  PrototypeStation(
    id: 'sv-2',
    name: 'Sunvine Express — Race Course',
    address: 'Ring Road Charging Plaza',
    fullAddress: 'Race Course Ring Rd, Rajkot, Gujarat 360001, India',
    distanceKm: '2.9km away',
    connectors: ['DC'],
    status: StationStatus.busy,
    freePorts: 0,
    totalPorts: 2,
    maxKw: 60,
    pricePerKwh: '₹19.90/kWh',
    etaMinutes: 9,
    open247: true,
    isSunvineOwned: true,
    latitude: 22.3018,
    longitude: 70.7932,
    chargers: [
      PrototypeCharger(
        name: 'Sunvine Hyper 60kW',
        type: 'DC',
        powerKw: '60kW',
        pricePerKwh: '₹19.90/kWh',
        connectorType: 'CCS-2',
        lastUsed: '1 hour ago',
        compatible: true,
      ),
    ],
  ),
  PrototypeStation(
    id: 'sv-3',
    name: 'Sunvine Depot — 150ft Ring Rd',
    address: 'Nana Mava Circle',
    fullAddress: '150ft Ring Road, Nana Mava, Rajkot, Gujarat 360005, India',
    distanceKm: '3.4km away',
    connectors: ['AC', 'DC'],
    status: StationStatus.available,
    freePorts: 3,
    totalPorts: 4,
    maxKw: 60,
    pricePerKwh: '₹17.50/kWh',
    etaMinutes: 11,
    open247: true,
    isSunvineOwned: true,
    latitude: 22.2755,
    longitude: 70.7795,
    chargers: [
      PrototypeCharger(
        name: 'Sunvine Hyper 60kW',
        type: 'DC',
        powerKw: '60kW',
        pricePerKwh: '₹17.50/kWh',
        connectorType: 'CCS-2',
        lastUsed: '10 mins ago',
        compatible: true,
      ),
      PrototypeCharger(
        name: 'Sunvine AC 7kW',
        type: 'AC',
        powerKw: '7kW',
        pricePerKwh: '₹13.50/kWh',
        connectorType: 'Type-2',
        lastUsed: '45 mins ago',
        compatible: true,
      ),
    ],
  ),
  PrototypeStation(
    id: 'ext-3',
    name: 'Shreenathji Motors (Public)',
    address: 'ShriRang Nagar-18',
    fullAddress: 'ShriRang Nagar-18, Rajkot, Gujarat 360005, India',
    distanceKm: '4.2km away',
    connectors: ['AC', 'DC'],
    status: StationStatus.offline,
    freePorts: 0,
    totalPorts: 2,
    maxKw: 22,
    pricePerKwh: '₹16.95/kWh',
    etaMinutes: 14,
    open247: true,
    isSunvineOwned: false,
    latitude: 22.2795,
    longitude: 70.7990,
    chargers: [
      PrototypeCharger(
        name: 'Public Charger 1',
        type: 'AC',
        powerKw: '7.4kW',
        pricePerKwh: '₹16.95/kWh',
        connectorType: 'Type-2',
        lastUsed: '27 days ago',
        compatible: true,
      ),
    ],
  ),
];
