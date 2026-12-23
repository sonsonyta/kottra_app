import 'package:flutter/material.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/widgets/pill_bottom_nav.dart';

/// Bottom navigation for the management shell (mirrors the employee
/// MainScreen nav).
class ManagementBottomNav extends StatelessWidget {
  const ManagementBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.pendingRequests,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final int pendingRequests;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PillBottomNav(
      currentIndex: currentIndex,
      onTap: onTap,
      items: [
        PillNavItem(icon: Icons.home_rounded, label: l10n.home),
        PillNavItem(
          icon: Icons.calendar_month_rounded,
          label: l10n.attendance,
        ),
        PillNavItem(
          icon: Icons.inbox_rounded,
          label: l10n.requests,
          badge: pendingRequests,
        ),
        PillNavItem(icon: Icons.account_circle, label: l10n.profile),
      ],
    );
  }
}
