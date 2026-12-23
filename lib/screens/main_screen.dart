import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kottra_app/screens/tabs/attendance_tab.dart';
import 'package:kottra_app/screens/tabs/home/home_tab.dart';
import 'package:kottra_app/screens/tabs/payroll_tab.dart';
import 'package:kottra_app/config/feature_flags.dart';
import 'package:kottra_app/screens/tabs/profile/profile_tab.dart';
import 'package:kottra_app/screens/tabs/tab_colors.dart';
import 'package:kottra_app/screens/update/update_dialog.dart';
import 'package:kottra_app/services/notification_service.dart';
import 'package:kottra_app/view_models/attendance_view_model.dart';
import 'package:kottra_app/view_models/main_view_model.dart';
import 'package:kottra_app/view_models/profile_view_model.dart';
import 'package:kottra_app/widgets/pill_bottom_nav.dart';

import '../l10n/app_localizations.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  late final MainViewModel _viewModel;
  late final AttendanceViewModel _attendanceViewModel;
  late final ProfileViewModel _profileViewModel;
  Timer? _clockTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _viewModel = MainViewModel();
    _attendanceViewModel = AttendanceViewModel();
    _profileViewModel = ProfileViewModel();
    _startClock();
    WidgetsBinding.instance.addObserver(this);
    NotificationService.instance.pendingTap.addListener(_onNotificationTap);
    // Remind about a new app release once the first frame is up.
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkUpdateThenTap());
  }

  void _onNotificationTap() {
    if (NotificationService.instance.pendingTap.value != null) {
      _checkUpdateThenTap();
    }
  }

  /// Opens the tapped notification's screen, but only after the update check:
  /// a page pushed over a required-update dialog would let staff get past it.
  Future<void> _checkUpdateThenTap() async {
    if (!mounted) return;
    try {
      await checkForAppUpdate(context);
    } catch (e) {
      debugPrint('Error checking for an app update: $e');
    }
    if (!mounted || isUpdateDialogOpen) return;

    final pendingTap = NotificationService.instance.pendingTap;
    final target = pendingTap.value;
    if (target == null) return;
    pendingTap.value = null;

    switch (target) {
      case NotificationTapTarget.leaves:
        // Already there: the list updates live, so don't stack a second one.
        if (GoRouter.of(context).state.matchedLocation == '/leaves') return;
        context.push('/leaves', extra: _profileViewModel);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from the background (e.g. after the store page): check again, so
    // a required update keeps blocking and a new release is noticed.
    if (state == AppLifecycleState.resumed) _checkUpdateThenTap();
  }

  void _startClock() {
    _clockTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    NotificationService.instance.pendingTap.removeListener(_onNotificationTap);
    _clockTimer?.cancel();
    _viewModel.dispose();
    _attendanceViewModel.dispose();
    _profileViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    return ListenableBuilder(
      listenable: Listenable.merge([
        _viewModel,
        _attendanceViewModel,
        _profileViewModel,
      ]),
      builder: (context, _) {
        return Scaffold(
          backgroundColor: c.background,
          extendBody: true,
          body: IndexedStack(
            index: _viewModel.currentTabIndex,
            children: [
              HomeTab(
                viewModel: _viewModel,
                attendanceViewModel: _attendanceViewModel,
                profileViewModel: _profileViewModel,
                now: _now,
              ),
              AttendanceTab(attendanceViewModel: _attendanceViewModel),
              if (FeatureFlags.enablePayroll) PayrollTab(viewModel: _viewModel),
              ProfileTab(viewModel: _profileViewModel, onLogout: _handleLogout),
            ],
          ),
          bottomNavigationBar: _BottomNav(
            currentIndex: _viewModel.currentTabIndex,
            onTap: _viewModel.setTabIndex,
          ),
        );
      },
    );
  }

  Future<void> _handleLogout() async {
    await _viewModel.logout();
    if (!mounted) return;
    context.go('/login');
  }
}

// ════════════════════════════════════════════════════════════════════════════════
// Bottom Navigation
// ════════════════════════════════════════════════════════════════════════════════

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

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
        if (FeatureFlags.enablePayroll)
          PillNavItem(icon: Icons.payments_rounded, label: l10n.payroll),
        PillNavItem(icon: Icons.account_circle, label: l10n.profile),
      ],
    );
  }
}
