import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/sunvine_api_client.dart';
import '../../data/prototype_stations.dart';
import '../../data/stations_repository.dart';

/// Lifted discovery and map state preserved across fold, unfold, and rotation.
class MapDiscoveryController extends ChangeNotifier {
  final GlobalKey mapWidgetKey = GlobalKey(debugLabel: 'sunvine_map_widget');

  List<PrototypeStation> _stations = List<PrototypeStation>.from(
    prototypeStations,
  );
  String _selectedVehicle = '2-Wheeler';
  bool _onlyAvailable = false;
  bool _onlyFast = false;
  bool _onlySunvineOwned = false;
  bool _isListView = false;
  String _selectedStationId = prototypeStations.first.id;
  LatLng? _userLocation;
  bool _hasLocationPermission = false;
  LatLng _cameraTarget = const LatLng(prototypeUserLat, prototypeUserLng);
  double _cameraZoom = 13.8;
  bool _locationTimedOut = false;

  String get selectedVehicle => _selectedVehicle;
  bool get onlyAvailable => _onlyAvailable;
  bool get onlyFast => _onlyFast;
  bool get onlySunvineOwned => _onlySunvineOwned;
  bool get isListView => _isListView;
  String get selectedStationId => _selectedStationId;
  LatLng? get userLocation => _userLocation;
  bool get hasLocationPermission => _hasLocationPermission;
  LatLng get cameraTarget => _cameraTarget;
  double get cameraZoom => _cameraZoom;
  bool get locationTimedOut => _locationTimedOut;

  int get availableCount => _stations.where((s) => s.available).length;
  int get fastCount =>
      _stations.where((s) => s.connectors.contains('DC')).length;
  int get sunvineCount => _stations.where((s) => s.isSunvineOwned).length;

  List<PrototypeStation> get filteredStations {
    return _stations.where((s) {
      if (_onlyAvailable && !s.available) return false;
      if (_onlyFast && !s.connectors.contains('DC')) return false;
      if (_onlySunvineOwned && !s.isSunvineOwned) return false;
      return true;
    }).toList();
  }

  Future<void> loadRemoteStations() async {
    try {
      final remote = await StationsRepository().fetchStations(
        lat: _userLocation?.latitude,
        lng: _userLocation?.longitude,
      );
      if (remote.isEmpty) return;
      _stations = [...remote, ...prototypeStations];
      _selectedStationId = _stations.first.id;
      _ensureValidSelection();
      notifyListeners();
    } on SunvineApiException {
      // Retain local discovery list when backend is unreachable.
    }
  }

  void setVehicle(String vehicle) {
    if (_selectedVehicle == vehicle) return;
    _selectedVehicle = vehicle;
    notifyListeners();
  }

  void toggleAvailable() {
    _onlyAvailable = !_onlyAvailable;
    _ensureValidSelection();
    notifyListeners();
  }

  void toggleFast() {
    _onlyFast = !_onlyFast;
    _ensureValidSelection();
    notifyListeners();
  }

  void toggleSunvineOwned() {
    _onlySunvineOwned = !_onlySunvineOwned;
    _ensureValidSelection();
    notifyListeners();
  }

  void setListView(bool value) {
    if (_isListView == value) return;
    _isListView = value;
    notifyListeners();
  }

  void selectStation(String id) {
    if (_selectedStationId == id) return;
    _selectedStationId = id;
    notifyListeners();
  }

  void setUserLocation(LatLng location, {bool hasPermission = true}) {
    _userLocation = location;
    _hasLocationPermission = hasPermission;
    notifyListeners();
  }

  void updateCamera(LatLng target, double zoom) {
    _cameraTarget = target;
    _cameraZoom = zoom;
  }

  void markLocationTimedOut() {
    _locationTimedOut = true;
    notifyListeners();
  }

  void consumeLocationTimeout() {
    if (!_locationTimedOut) return;
    _locationTimedOut = false;
  }

  void _ensureValidSelection() {
    final list = filteredStations;
    if (list.isNotEmpty && !list.any((s) => s.id == _selectedStationId)) {
      _selectedStationId = list.first.id;
    }
  }
}

class MapDiscoveryScope extends InheritedNotifier<MapDiscoveryController> {
  const MapDiscoveryScope({
    required MapDiscoveryController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  static MapDiscoveryController of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<MapDiscoveryScope>();
    assert(scope != null, 'MapDiscoveryScope not found in widget tree.');
    return scope!.notifier!;
  }
}
