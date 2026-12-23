import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/services/account_service.dart';
import 'package:kottra_app/view_models/delete_account_view_model.dart';

import '../fakes/fake_account_service.dart';

void main() {
  late FakeAccountService service;

  DeleteAccountViewModel create(AccountLogin login) {
    service = FakeAccountService(login);
    final vm = DeleteAccountViewModel(accountService: service);
    addTearDown(vm.dispose);
    return vm;
  }

  test('checks the password, deletes, then signs out', () async {
    final vm = create(AccountLogin.password);
    await vm.submit(password: 'secret');
    expect(service.calls, ['reauthenticate:secret', 'delete', 'signOut']);
    expect(vm.result, AccountDeletion.deleted);
    expect(vm.error, isNull);
  });

  test('needs a password', () async {
    final vm = create(AccountLogin.password);
    await vm.submit();
    expect(vm.error, DeleteAccountError.missingPassword);
    expect(service.calls, isEmpty);
  });

  test('a wrong password deletes nothing', () async {
    final vm = create(AccountLogin.password);
    service.reauthError = FirebaseAuthException(code: 'wrong-password');
    await vm.submit(password: 'nope');
    expect(vm.error, DeleteAccountError.wrongPassword);
    expect(service.calls, ['reauthenticate:nope']);
  });

  test('closing Google\'s window cancels without an error', () async {
    final vm = create(AccountLogin.google);
    service.reauthenticated = false;
    await vm.submit();
    expect(service.calls, ['reauthenticate:']);
    expect((vm.result, vm.error, vm.isLoading), (null, null, false));
  });

  test('an employee sends a request and stays signed in', () async {
    final vm = create(AccountLogin.employee);
    service.outcome = AccountDeletion.requested;
    await vm.submit();
    expect(service.calls, ['delete']);
    expect(vm.result, AccountDeletion.requested);
  });

  test('names the stores an only owner still has', () async {
    final vm = create(AccountLogin.google);
    service.deleteError = const OwnsStoreException(['Cafe']);
    await vm.submit();
    expect(vm.error, DeleteAccountError.ownsStore);
    expect(vm.ownedStores, ['Cafe']);
    expect(service.calls, isNot(contains('signOut')));
  });

  test('offline is reported as a connection problem', () async {
    final vm = create(AccountLogin.google);
    service.deleteError = FirebaseFunctionsException(
      code: 'unavailable',
      message: '',
    );
    await vm.submit();
    expect(vm.error, DeleteAccountError.network);
  });

  test('a failed sign-out still counts as deleted', () async {
    final vm = create(AccountLogin.google);
    service.signOutError = Exception('plugin');
    await vm.submit();
    expect(vm.result, AccountDeletion.deleted);
    expect(vm.error, isNull);
  });

  test('confirms with Apple when linked, but only on iOS', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(
      AccountService.loginFor({'google.com', 'apple.com'}),
      AccountLogin.apple,
    );
    expect(AccountService.loginFor({'google.com'}), AccountLogin.google);
    expect(AccountService.loginFor({'password'}), AccountLogin.password);

    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(
      AccountService.loginFor({'google.com', 'apple.com'}),
      AccountLogin.google,
    );
  });

  test('refuses a reply it does not know', () {
    expect(
      AccountService.parseResult({'status': 'requested'}),
      AccountDeletion.requested,
    );
    expect(() => AccountService.parseResult(null), throwsFormatException);
  });
}
