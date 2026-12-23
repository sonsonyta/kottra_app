import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/services/store_service.dart';

void main() {
  Map<String, dynamic> store(String name, {bool isActive = true}) => {
    'storeName': name,
    'userRoles': [
      {'uid': 'u1', 'role': 'Owner', 'isActive': isActive},
    ],
  };

  test('returns active memberships sorted by name', () {
    final memberships = StoreService.membershipsFrom('u1', {
      's1': store('Zebra'),
      's2': store('Apple'),
      's3': store('Old', isActive: false),
    }, fromCache: false);
    expect(memberships.map((m) => m.storeId), ['s2', 's1']);
  });

  test('none on the server means the user has no store', () {
    expect(
      StoreService.membershipsFrom('u1', {}, fromCache: false),
      isEmpty,
    );
  });

  test('none in the offline cache is an error, not "no store"', () {
    expect(
      () => StoreService.membershipsFrom('u1', {}, fromCache: true),
      throwsA(isA<StoresUnavailableException>()),
    );
  });

  test('stores saved on the device still open offline', () {
    final memberships = StoreService.membershipsFrom('u1', {
      's1': store('Shop'),
    }, fromCache: true);
    expect(memberships.single.storeId, 's1');
  });
}
