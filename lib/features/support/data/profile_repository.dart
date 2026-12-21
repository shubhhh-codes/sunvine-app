import '../../../core/network/sunvine_api_client.dart';

class UserProfileModel {
  const UserProfileModel({
    required this.id,
    required this.phone,
    this.fullName,
    required this.status,
  });

  final String id;
  final String phone;
  final String? fullName;
  final String status;

  String get displayName => (fullName != null && fullName!.trim().isNotEmpty)
      ? fullName!.trim()
      : 'Sunvine Rider';

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? json['full_name']?.toString(),
      status: json['status']?.toString() ?? 'ACTIVE',
    );
  }
}

class UserVehicleModel {
  const UserVehicleModel({
    required this.id,
    required this.vehicleType,
    required this.makeModel,
    required this.connectorType,
    required this.isDefault,
  });

  final String id;
  final String vehicleType; // '2W' or '4W'
  final String makeModel;
  final String connectorType;
  final bool isDefault;

  String get categoryLabel => vehicleType == '2W' ? '2-Wheeler' : '4-Wheeler';

  factory UserVehicleModel.fromJson(Map<String, dynamic> json) {
    return UserVehicleModel(
      id: json['id']?.toString() ?? '',
      vehicleType:
          json['vehicleType']?.toString() ??
          json['vehicle_type']?.toString() ??
          '4W',
      makeModel:
          json['makeModel']?.toString() ??
          json['make_model']?.toString() ??
          'EV',
      connectorType:
          json['connectorType']?.toString() ??
          json['connector_type']?.toString() ??
          'CCS2',
      isDefault:
          (json['isDefault'] as bool?) ??
          (json['is_default'] as bool?) ??
          false,
    );
  }
}

class ProfileSnapshot {
  const ProfileSnapshot({required this.user, required this.vehicles});

  final UserProfileModel user;
  final List<UserVehicleModel> vehicles;
}

class ProfileRepository {
  ProfileRepository({SunvineApiClient? client})
    : _client = client ?? SunvineApiClient();

  final SunvineApiClient _client;

  Future<ProfileSnapshot> getProfile() async {
    final json = await _client.getJson('/v1/me');
    final user = UserProfileModel.fromJson(
      json['user'] as Map<String, dynamic>,
    );
    final rawVehicles = (json['vehicles'] as List<dynamic>? ?? const []);
    final vehicles = rawVehicles
        .map((item) => UserVehicleModel.fromJson(item as Map<String, dynamic>))
        .toList();
    return ProfileSnapshot(user: user, vehicles: vehicles);
  }

  Future<UserProfileModel> updateName(String fullName) async {
    final json = await _client.patchJson('/v1/me', {
      'fullName': fullName.trim(),
    });
    return UserProfileModel.fromJson(json['user'] as Map<String, dynamic>);
  }

  Future<void> deleteAccount() async {
    await _client.deleteJson('/v1/me');
  }

  Future<UserVehicleModel> addVehicle({
    required String vehicleType,
    required String makeModel,
    required String connectorType,
    bool isDefault = false,
  }) async {
    final json = await _client.postJson('/v1/me/vehicles', {
      'vehicleType': vehicleType,
      'makeModel': makeModel.trim(),
      'connectorType': connectorType.trim(),
      'isDefault': isDefault,
    });
    return UserVehicleModel.fromJson(json['vehicle'] as Map<String, dynamic>);
  }

  Future<UserVehicleModel> setDefaultVehicle(String vehicleId) async {
    final json = await _client.patchJson('/v1/me/vehicles/$vehicleId', {
      'isDefault': true,
    });
    return UserVehicleModel.fromJson(json['vehicle'] as Map<String, dynamic>);
  }

  Future<void> deleteVehicle(String vehicleId) async {
    await _client.deleteJson('/v1/me/vehicles/$vehicleId');
  }
}
