import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/models/store_user_role.dart';
import 'package:kottra_app/services/auth_service.dart';
import 'package:kottra_app/services/store_service.dart';
import 'package:kottra_app/view_models/manager_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeUser implements User {
  @override
  String get uid => 'u1';

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class FakeFirebaseAuth implements FirebaseAuth {
  @override
  User? get currentUser => FakeUser();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class FakeAuthService implements AuthServiceBase {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class FakeStoreService implements StoreService {
  /// Null means the stores can't be reached.
  List<StoreMembership>? memberships;

  @override
  Future<List<StoreMembership>> findMembershipsForUid(String uid) async =>
      memberships ?? (throw const StoresUnavailableException());

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  late FakeStoreService stores;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    stores = FakeStoreService();
  });

  Future<ManagerViewModel> load() async {
    final vm = ManagerViewModel(
      authService: FakeAuthService(),
      firebaseAuth: FakeFirebaseAuth(),
      storeService: stores,
    );
    addTearDown(vm.dispose);
    await pumpEventQueue();
    return vm;
  }

  test('no connection shows an error, and retrying opens the store', () async {
    final vm = await load();
    expect(vm.isLoading, isFalse);
    expect(vm.hasNoRole, isFalse);
    expect(vm.errorMessage, isNotNull);

    stores.memberships = const [
      StoreMembership(
        storeId: 's1',
        storeName: 'Shop',
        userRole: StoreUserRole(uid: 'u1', role: StoreRole.owner),
      ),
    ];
    await vm.refresh();
    expect(vm.errorMessage, isNull);
    expect(vm.selectedMembership?.storeId, 's1');
  });

  test('a user without a store is told so', () async {
    stores.memberships = const [];
    final vm = await load();
    expect(vm.hasNoRole, isTrue);
    expect(vm.errorMessage, isNull);
  });
}
