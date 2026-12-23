import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kottra_app/config/feature_flags.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/screens/delete_account_screen.dart';
import 'package:kottra_app/screens/tabs/tab_colors.dart';

/// Shown to someone who is signed in but not in any store yet, usually after a
/// first Google login: what to ask the store owner for, and how to carry on.
class NoStoreView extends StatelessWidget {
  const NoStoreView({
    super.key,
    required this.name,
    required this.email,
    required this.onCheckAgain,
    required this.onLogout,
  });

  final String name;

  /// What the owner searches for to add this person. May be empty.
  final String email;
  final VoidCallback onCheckAgain;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: c.shadowSubtle,
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: c.infoLight,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.storefront_outlined,
                          color: c.primary,
                          size: 28,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.welcomeUser(name),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      email.isEmpty
                          ? l10n.noStoreRoleMessage
                          : l10n.noStoreAskOwner,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: c.textSecondary),
                    ),
                    if (email.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _EmailBox(email: email),
                    ],
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: onCheckAgain,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kBrandPrimary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        minimumSize: const Size.fromHeight(52),
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(Icons.refresh_rounded, size: 20),
                      label: Text(
                        l10n.noStoreCheckAgain,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.noStoreEmployeeHint,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.textSecondary),
              ),
              Center(
                child: TextButton.icon(
                  onPressed: onLogout,
                  style: TextButton.styleFrom(foregroundColor: c.error),
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: Text(l10n.logout),
                ),
              ),
              if (FeatureFlags.enableAccountDeletion)
                Center(
                  child: TextButton(
                    onPressed: () => DeleteAccountScreen.open(context),
                    style: TextButton.styleFrom(
                      foregroundColor: c.textSecondary,
                    ),
                    child: Text(l10n.deleteAccount),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The email with a button that copies it, to send to the store owner.
class _EmailBox extends StatelessWidget {
  const _EmailBox({required this.email});

  final String email;

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final copied = AppLocalizations.of(context)!.noStoreEmailCopied;
    await Clipboard.setData(ClipboardData(text: email));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(copied)));
  }

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    return Container(
      padding: const EdgeInsets.only(left: 16, right: 4),
      decoration: BoxDecoration(
        color: c.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.fieldBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              email,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
          ),
          IconButton(
            onPressed: () => _copy(context),
            tooltip: AppLocalizations.of(context)!.noStoreCopyEmail,
            icon: Icon(Icons.copy_rounded, size: 20, color: c.primary),
          ),
        ],
      ),
    );
  }
}
