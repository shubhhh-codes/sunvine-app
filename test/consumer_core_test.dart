import 'package:flutter_test/flutter_test.dart';

import 'package:sunvine_ev/core/platform/sunvine_platform_bridge.dart';
import 'package:sunvine_ev/features/home/data/buzz_repository.dart';
import 'package:sunvine_ev/features/support/data/profile_repository.dart';

void main() {
  test('parseChargeDeepLinkCode parses sunvine:// and https:// URLs', () {
    expect(
      SunvinePlatformBridge.parseChargeDeepLinkCode(
        'sunvine://charge?code=SUNVINE-SIM-001-C1',
      ),
      'SUNVINE-SIM-001-C1',
    );
    expect(
      SunvinePlatformBridge.parseChargeDeepLinkCode(
        'https://sunvine.in/charge/SUNVINE-SIM-001-C2',
      ),
      'SUNVINE-SIM-001-C2',
    );
    expect(
      SunvinePlatformBridge.parseChargeDeepLinkCode('https://example.com/foo'),
      isNull,
    );
  });

  test('UserProfileModel and UserVehicleModel parse backend payloads', () {
    final profile = UserProfileModel.fromJson({
      'id': 'u-1',
      'phone': '+919876543210',
      'fullName': 'Shubh',
      'status': 'ACTIVE',
    });
    expect(profile.displayName, 'Shubh');
    expect(profile.phone, '+919876543210');

    final vehicle = UserVehicleModel.fromJson({
      'id': 'v-1',
      'vehicle_type': '2W',
      'make_model': 'Ather 450X',
      'connector_type': 'Type2',
      'is_default': true,
    });
    expect(vehicle.categoryLabel, '2-Wheeler');
    expect(vehicle.makeModel, 'Ather 450X');
    expect(vehicle.isDefault, isTrue);
  });

  test('BuzzPostModel parses snake_case backend response', () {
    final post = BuzzPostModel.fromJson({
      'id': 'b-1',
      'title': 'Noida Hub Live',
      'summary': '60kW CCS2 hub now active',
      'tag': '#Sunvine',
      'is_coming_soon': false,
      'created_at': '2026-12-21T10:00:00Z',
    });
    expect(post.title, 'Noida Hub Live');
    expect(post.tag, '#Sunvine');
    expect(post.isComingSoon, isFalse);
  });
}
