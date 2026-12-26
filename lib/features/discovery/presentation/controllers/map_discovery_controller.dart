import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/sunvine_api_client.dart';
import '../../data/prototype_stations.dart';
import '../../data/stations_repository.dart';
import 'map_camera_helper.dart';

/// Navigation stages for the Nawgati-style 3-state discovery map flow.
enum MapFlowStage { home, list, detail }

/// Lifted discovery and map state preserved across fold, unfold, and rotation.
class MapDiscoveryController extends ChangeNotifier {
  MapDiscoveryController({List<PrototypeStation> initialStations = const []})
    : _stations = List<PrototypeStation>.from(initialStations),
      _selectedStationId = initialStations.isNotEmpty
          ? initialStations.first.id
          : '';

  final GlobalKey mapWidgetKey = GlobalKey(debugLabel: 'sunvine_map_widget');

  List<PrototypeStation> _stations;
  String _selectedVehicle = '2-Wheeler';
  bool _onlyAvailable = false;
  bool _onlyFast = false;
  bool _onlySunvineOwned = false;
  String? _connectorFilter;
  int _minPowerKw = 0;
  double? _maxDistanceKm;
  MapFlowStage _flowStage = MapFlowStage.home;
  MapFlowStage _previousStage = MapFlowStage.home;
  String _selectedStationId;
  LatLng? _userLocation;
  bool _hasLocationPermission = false;
  LatLng _cameraTarget = const LatLng(prototypeUserLat, prototypeUserLng);
  double _cameraZoom = 13.8;
  bool _locationTimedOut = false;
  bool _loadingStations = false;
  bool _hasLoadedOnce = false;
  bool _hasPendingAreaSearch = false;
  String? _stationsError;
  final Map<String, RoadDistanceEntry> _roadDistances = {};

  String get selectedVehicle => _selectedVehicle;
  bool get onlyAvailable => _onlyAvailable;
  bool get onlyFast => _onlyFast;
  bool get onlySunvineOwned => _onlySunvineOwned;
  String? get connectorFilter => _connectorFilter;
  int get minPowerKw => _minPowerKw;
  double? get maxDistanceKm => _maxDistanceKm;
  MapFlowStage get flowStage => _flowStage;
  bool get isListView => _flowStage == MapFlowStage.list;
  String get selectedStationId => _selectedStationId;
  LatLng? get userLocation => _userLocation;
  bool get hasLocationPermission => _hasLocationPermission;
  LatLng get cameraTarget => _cameraTarget;
  double get cameraZoom => _cameraZoom;
  bool get locationTimedOut => _locationTimedOut;
  bool get loadingStations => _loadingStations;
  bool get hasLoadedOnce => _hasLoadedOnce;
  bool get hasPendingAreaSearch => _hasPendingAreaSearch;
  String? get stationsError => _stationsError;
  List<PrototypeStation> get allStations => _stations;

  int get availableCount => _stations.where((s) => s.available).length;
  int get fastCount =>
      _stations.where((s) => s.connectors.contains('DC')).length;
  int get sunvineCount => _stations.where((s) => s.isSunvineOwned).length;

  List<PrototypeStation> get filteredStations {
    final result = <PrototypeStation>[];
    for (final raw in _stations) {
      final s = applyEffectiveStationDistance(
        raw,
        roadDistances: _roadDistances,
        selectedStationId: _selectedStationId,
      );
      if (matchesStationFilters(
        s,
        onlyAvailable: _onlyAvailable,
        onlyFast: _onlyFast,
        onlySunvineOwned: _onlySunvineOwned,
        connectorFilter: _connectorFilter,
        minPowerKw: _minPowerKw,
        maxDistanceKm: _maxDistanceKm,
      )) {
        result.add(s);
      }
    }
    return result;
  }

  void setSelectedRoadDistance(
    String? stationId,
    int? distanceMeters, {
    int? durationSeconds,
  }) {
    if (stationId == null || distanceMeters == null) return;
    _roadDistances[stationId] = (
      distanceMeters: distanceMeters,
      durationSeconds: durationSeconds ?? 0,
    );
    notifyListeners();
  }

  Future<void> _refreshRoadMatrix() async {
    final updated = await populateRoadDistanceMatrix(
      origin: _userLocation,
      stations: _stations,
      roadDistances: _roadDistances,
    );
    if (updated) notifyListeners();
  }

  Future<void> loadRemoteStations({
    double? lat,
    double? lng,
    double? minLat,
    double? maxLat,
    double? minLng,
    double? maxLng,
  }) async {
    _loadingStations = true;
    _hasPendingAreaSearch = false;
    _stationsError = null;
    notifyListeners();
    try {
      final remote = await StationsRepository().fetchStationsForViewport(
        lat: lat ?? _userLocation?.latitude,
        lng: lng ?? _userLocation?.longitude,
        minLat: minLat,
        maxLat: maxLat,
        minLng: minLng,
        maxLng: maxLng,
      );
      _stations = remote;
      _hasLoadedOnce = true;
      _ensureValidSelection();
      _refreshRoadMatrix();
    } on SunvineApiException catch (err) {
      _stationsError = err.message;
      _hasLoadedOnce = true;
    } finally {
      _loadingStations = false;
      notifyListeners();
    }
  }

  void applyFilters({
    bool? onlySunvineOwned,
    bool? onlyAvailable,
    String? connectorFilter,
    bool clearConnector = false,
    int? minPowerKw,
  }) {
    if (onlySunvineOwned != null) _onlySunvineOwned = onlySunvineOwned;
    if (onlyAvailable != null) _onlyAvailable = onlyAvailable;
    if (clearConnector) {
      _connectorFilter = null;
    } else if (connectorFilter != null) {
      _connectorFilter = connectorFilter;
    }
    if (minPowerKw != null) _minPowerKw = minPowerKw;
    _ensureValidSelection();
    notifyListeners();
  }

  void resetFilters() {
    _onlyAvailable = false;
    _onlyFast = false;
    _onlySunvineOwned = false;
    _connectorFilter = null;
    _minPowerKw = 0;
    _maxDistanceKm = null;
    _ensureValidSelection();
    notifyListeners();
  }

  void setMaxDistanceKm(double? km) {
    _maxDistanceKm = _maxDistanceKm == km ? null : km;
    _ensureValidSelection();
    notifyListeners();
  }

  void markAreaSearchNeeded() {
    if (_hasPendingAreaSearch) return;
    _hasPendingAreaSearch = true;
    notifyListeners();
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
    final next = value ? MapFlowStage.list : MapFlowStage.home;
    if (_flowStage == next) return;
    _previousStage = _flowStage;
    _flowStage = next;
    notifyListeners();
  }

  void openListStage() {
    if (_flowStage == MapFlowStage.list) return;
    _previousStage = MapFlowStage.home;
    _flowStage = MapFlowStage.list;
    notifyListeners();
  }

  void openDetailStage(String stationId) {
    _previousStage = _flowStage == MapFlowStage.list
        ? MapFlowStage.list
        : MapFlowStage.home;
    _selectedStationId = stationId;
    _flowStage = MapFlowStage.detail;
    notifyListeners();
  }

  void popFlowStage() {
    if (_flowStage == MapFlowStage.home) return;
    _flowStage = _flowStage == MapFlowStage.detail
        ? _previousStage
        : MapFlowStage.home;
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
    _refreshRoadMatrix();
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
    if (list.isEmpty) {
      _selectedStationId = '';
    } else if (!list.any((s) => s.id == _selectedStationId)) {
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
