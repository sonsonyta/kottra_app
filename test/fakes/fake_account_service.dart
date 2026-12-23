import 'package:kottra_app/services/account_service.dart';

class FakeAccountService implements AccountServiceBase {
  FakeAccountService(this.login);

  @override
  final AccountLogin login;

  bool reauthenticated = true;
  AccountDeletion outcome = AccountDeletion.deleted;
  Exception? reauthError;
  Exception? deleteError;
  Exception? signOutError;
  final List<String> calls = [];

  @override
  Future<bool> reauthenticate({String? password}) async {
    calls.add('reauthenticate:${password ?? ''}');
    if (reauthError != null) throw reauthError!;
    return reauthenticated;
  }

  @override
  Future<AccountDeletion> deleteAccount() async {
    calls.add('delete');
    if (deleteError != null) throw deleteError!;
    return outcome;
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    if (signOutError != null) throw signOutError!;
  }
}
