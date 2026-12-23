import 'package:flutter/material.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/screens/tabs/tab_colors.dart';
import 'package:kottra_app/services/account_service.dart';
import 'package:kottra_app/view_models/delete_account_view_model.dart';
import 'package:kottra_app/widgets/brand_app_bar.dart';

/// Explains what deleting the account does, then deletes it. Employees send a
/// request to their store instead, which owns their account.
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key, this.viewModel});

  final DeleteAccountViewModel? viewModel;

  static Future<void> open(BuildContext context) =>
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(builder: (_) => const DeleteAccountScreen()),
      );

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  late final DeleteAccountViewModel _viewModel;
  final TextEditingController _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = widget.viewModel ?? DeleteAccountViewModel();
  }

  @override
  void dispose() {
    if (widget.viewModel == null) _viewModel.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _isEmployee => _viewModel.login == AccountLogin.employee;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_viewModel.validate(_password.text)) return;
    if (!await _confirm() || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final deletedMessage = AppLocalizations.of(context)!.deleteAccountDone;
    await _viewModel.submit(password: _password.text);
    // Signing out makes the router replace this screen with the login screen.
    if (_viewModel.result == AccountDeletion.deleted) {
      messenger.showSnackBar(SnackBar(content: Text(deletedMessage)));
    }
  }

  Future<bool> _confirm() async {
    final l10n = AppLocalizations.of(context)!;
    final c = appColors(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          _isEmployee
              ? l10n.deleteAccountRequestConfirm
              : l10n.deleteAccountConfirm,
        ),
        content: _isEmployee ? null : Text(l10n.deleteAccountConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel, style: TextStyle(color: c.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              _isEmployee ? l10n.deleteAccountSendRequest : l10n.deleteAccount,
              style: TextStyle(color: c.error, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) => PopScope(
        canPop: !_viewModel.isLoading,
        child: Scaffold(
          backgroundColor: c.background,
          appBar: brandAppBar(context, l10n.deleteAccount),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: _viewModel.result == AccountDeletion.requested
                  ? _buildRequested(c, l10n)
                  : _buildForm(c, l10n),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildRequested(AppColors c, AppLocalizations l10n) => [
    const SizedBox(height: 24),
    Icon(Icons.check_circle_outline_rounded, size: 56, color: c.success),
    const SizedBox(height: 16),
    Text(
      l10n.deleteAccountRequested,
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 15, color: c.textPrimary),
    ),
  ];

  List<Widget> _buildForm(AppColors c, AppLocalizations l10n) {
    final error = _viewModel.error;
    return [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEmployee
                  ? l10n.deleteAccountEmployeeInfo
                  : l10n.deleteAccountInfo,
              style: TextStyle(fontSize: 15, color: c.textPrimary),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.deleteAccountKept,
              style: TextStyle(fontSize: 14, color: c.textSecondary),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      if (_viewModel.login == AccountLogin.password)
        TextField(
          controller: _password,
          enabled: !_viewModel.isLoading,
          obscureText: true,
          autofillHints: const [AutofillHints.password],
          decoration: InputDecoration(
            labelText: l10n.deleteAccountPassword,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onSubmitted: (_) => _submit(),
        ),
      if (_viewModel.login == AccountLogin.google ||
          _viewModel.login == AccountLogin.apple)
        Text(
          _viewModel.login == AccountLogin.apple
              ? l10n.deleteAccountAppleHint
              : l10n.deleteAccountGoogleHint,
          style: TextStyle(fontSize: 14, color: c.textSecondary),
        ),
      if (error != null) ...[
        const SizedBox(height: 12),
        Text(
          _messageFor(error, l10n),
          style: TextStyle(fontSize: 14, color: c.error),
        ),
      ],
      const SizedBox(height: 20),
      FilledButton(
        onPressed: _viewModel.isLoading ? null : _submit,
        style: FilledButton.styleFrom(
          backgroundColor: c.error,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: const StadiumBorder(),
        ),
        child: _viewModel.isLoading
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(
                _isEmployee
                    ? l10n.deleteAccountSendRequest
                    : l10n.deleteAccount,
              ),
      ),
    ];
  }

  String _messageFor(DeleteAccountError error, AppLocalizations l10n) =>
      switch (error) {
        DeleteAccountError.missingPassword => l10n.deleteAccountErrorNoPassword,
        DeleteAccountError.wrongPassword =>
          l10n.deleteAccountErrorWrongPassword,
        DeleteAccountError.wrongAccount => l10n.deleteAccountErrorWrongAccount,
        DeleteAccountError.ownsStore => l10n.deleteAccountErrorOwnsStore(
          _viewModel.ownedStores.join(', '),
        ),
        DeleteAccountError.tooManyAttempts => l10n.loginErrorTooManyAttempts,
        DeleteAccountError.network => l10n.loginErrorNetwork,
        DeleteAccountError.unknown => l10n.deleteAccountErrorUnknown,
      };
}
