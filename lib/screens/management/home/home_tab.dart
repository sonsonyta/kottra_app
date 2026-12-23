import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kottra_app/config/feature_flags.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/screens/management/management_widgets.dart';
import 'package:kottra_app/screens/tabs/home/check_in_card.dart';
import 'package:kottra_app/screens/tabs/shared_widgets.dart';
import 'package:kottra_app/screens/tabs/tab_colors.dart';
import 'package:kottra_app/view_models/store_management_view_model.dart';

class ManagementHomeTab extends StatelessWidget {
  const ManagementHomeTab({
    super.key,
    required this.viewModel,
    this.onSwitchStore,
  });

  final StoreManagementViewModel viewModel;
  final VoidCallback? onSwitchStore;

  String _greeting(AppLocalizations l10n) {
    final h = DateTime.now().hour;
    if (h < 12) return l10n.goodMorning;
    if (h < 17) return l10n.goodAfternoon;
    return l10n.goodEvening;
  }

  // Same range as the Attendance tab's picker.
  Future<void> _pickHomeDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: viewModel.homeDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) viewModel.setHomeDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    final l10n = AppLocalizations.of(context)!;
    final selfAttendance = viewModel.selfAttendance;
    return CustomScrollView(
      slivers: [
        _buildHeader(context, c),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            16,
            20,
            16,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // The manager's own check-in/out, when their account is linked
              // to an employee record in this store.
              if (selfAttendance != null) ...[
                ListenableBuilder(
                  listenable: selfAttendance,
                  builder: (context, _) =>
                      CheckInCard(attendanceViewModel: selfAttendance),
                ),
                const SizedBox(height: 24),
              ],
              // Home's own day: starts on today; tap to pick another.
              Align(
                alignment: Alignment.centerLeft,
                child: Tooltip(
                  message: MaterialLocalizations.of(context).datePickerHelpText,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => _pickHomeDate(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            DateFormat(
                              'EEE, d MMM yyyy',
                              dateLocale(context),
                            ).format(viewModel.homeDate),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: c.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.calendar_month_rounded,
                            size: 18,
                            color: c.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              _SummaryStatRow(viewModel: viewModel),
              const SizedBox(height: 24),
              SectionHeaderText(text: l10n.manage, color: c),
              const SizedBox(height: 12),
              _ManageActionCard(
                icon: Icons.beach_access_rounded,
                iconColor: c.primary,
                iconBackground: c.infoLight,
                title: l10n.leaveRequests,
                subtitle: l10n.leaveRequestsSubtitle,
                badge: viewModel.pendingLeaveCount,
                color: c,
                onTap: () => viewModel.setNavIndex(2),
              ),
              const SizedBox(height: 12),
              _ManageActionCard(
                icon: Icons.schedule_rounded,
                iconColor: c.warning,
                iconBackground: c.warningLight,
                title: l10n.lateExcuses,
                subtitle: l10n.lateExcusesSubtitle,
                badge: viewModel.pendingLateExcuseCount,
                color: c,
                onTap: () => viewModel.setNavIndex(2),
              ),
              if (FeatureFlags.enableEarlyLeave) ...[
                const SizedBox(height: 12),
                _ManageActionCard(
                  icon: Icons.logout_rounded,
                  iconColor: c.primary,
                  iconBackground: c.infoLight,
                  title: l10n.earlyLeaveTitle,
                  subtitle: l10n.earlyLeaveSubtitle,
                  badge: viewModel.pendingEarlyLeaveCount,
                  color: c,
                  onTap: () => viewModel.setNavIndex(2),
                ),
              ],
              if (FeatureFlags.enableSalaryAdvance) ...[
                const SizedBox(height: 12),
                _ManageActionCard(
                  icon: Icons.payments_rounded,
                  iconColor: c.success,
                  iconBackground: c.successLight,
                  title: l10n.salaryAdvances,
                  subtitle: l10n.salaryAdvancesSubtitle,
                  badge: viewModel.pendingAdvanceCount,
                  color: c,
                  onTap: () => viewModel.setNavIndex(2),
                ),
              ],
              const SizedBox(height: 12),
              _ManageActionCard(
                icon: Icons.calendar_month_rounded,
                iconColor: c.success,
                iconBackground: c.successLight,
                title: l10n.attendance,
                subtitle: l10n.attendanceSubtitle,
                color: c,
                onTap: () => viewModel.setNavIndex(1),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  /// Gradient header mirroring the employee Home tab: store name, greeting,
  /// user name, date and avatar, with a switch-store action.
  Widget _buildHeader(BuildContext context, AppColors c) {
    final l10n = AppLocalizations.of(context)!;
    return SliverAppBar(
      expandedHeight: 160,
      pinned: true,
      elevation: 0,
      backgroundColor: c.primary,
      actions: [
        if (onSwitchStore != null)
          IconButton(
            icon: const Icon(Icons.swap_horiz_rounded, color: Colors.white),
            tooltip: l10n.switchStore,
            onPressed: onSwitchStore,
          ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [c.primaryDark, c.primary],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.storefront_rounded,
                              color: Colors.white70,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                viewModel.storeName ?? viewModel.storeId,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _greeting(l10n),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          viewModel.managerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          DateFormat(
                            'EEEE, d MMMM yyyy',
                            dateLocale(context),
                          ).format(DateTime.now()),
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  TabAvatar(
                    initials: initialsFor(viewModel.managerName),
                    imageUrl: viewModel.photoUrl,
                    imageBytes: viewModel.photoBytes,
                    size: 52,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryStatRow extends StatelessWidget {
  const _SummaryStatRow({required this.viewModel});

  final StoreManagementViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    final l10n = AppLocalizations.of(context)!;
    if (viewModel.homeLoading) {
      return const SizedBox(
        height: 74,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final coverage = viewModel.staffCoverage;
    final showCoverage = !viewModel.employeesLoading && coverage.totalStaff > 0;
    final isToday = viewModel.isHomeDateToday;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showCoverage) ...[
          _CoverageBar(
            label: l10n.staffCheckedInSummary(
              coverage.checkedIn,
              coverage.totalStaff,
            ),
            ratio: coverage.checkedInRatio,
          ),
          const SizedBox(height: 12),
        ],
        _chipRow([
          _StatChip(
            value: '${viewModel.presentCount}',
            label: l10n.present,
            color: c.success,
            background: c.successLight,
            icon: Icons.check_circle_outline_rounded,
          ),
          _StatChip(
            value: '${viewModel.lateCount}',
            label: l10n.late,
            color: c.warning,
            background: c.warningLight,
            icon: Icons.access_time_rounded,
          ),
          _StatChip(
            value: '${viewModel.absentCount}',
            label: l10n.absent,
            color: c.error,
            background: c.errorLight,
            icon: Icons.cancel_outlined,
          ),
          _StatChip(
            value: '${viewModel.leaveCount}',
            label: l10n.leave,
            color: c.primary,
            background: c.infoLight,
            icon: Icons.calendar_today_rounded,
          ),
        ]),
        const SizedBox(height: 10),
        _chipRow([
          _StatChip(
            // Needs the employee list; a dash until it loads.
            value: viewModel.employeesLoading
                ? '–'
                : '${coverage.notCheckedIn}',
            label: l10n.notCheckedIn,
            color: c.textSecondary,
            background: c.surfaceMuted,
            icon: Icons.person_search_rounded,
          ),
          // On a past day an open check-in was never closed.
          isToday
              ? _StatChip(
                  value: viewModel.employeesLoading
                      ? '–'
                      : '${coverage.onShift}',
                  label: l10n.onShift,
                  color: c.success,
                  background: c.successLight,
                  icon: Icons.work_history_rounded,
                )
              : _StatChip(
                  value: viewModel.employeesLoading
                      ? '–'
                      : '${coverage.onShift}',
                  label: l10n.missedCheckOut,
                  color: c.warning,
                  background: c.warningLight,
                  icon: Icons.logout_rounded,
                ),
          _StatChip(
            value: '${viewModel.dayOffCount}',
            label: l10n.dayOff,
            color: c.primary,
            background: c.infoLight,
            icon: Icons.weekend_rounded,
          ),
          _StatChip(
            value: '${viewModel.holidayCount}',
            label: l10n.holiday,
            color: c.holiday,
            background: c.holidayLight,
            icon: Icons.celebration_rounded,
          ),
        ]),
      ],
    );
  }

  /// Equal-width chips, all as tall as the tallest (a label may wrap).
  Widget _chipRow(List<Widget> chips) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < chips.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: chips[i]),
          ],
        ],
      ),
    );
  }
}

/// "12 of 15 staff checked in" with a progress bar.
class _CoverageBar extends StatelessWidget {
  const _CoverageBar({required this.label, required this.ratio});

  final String label;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.groups_rounded, color: c.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              color: c.success,
              backgroundColor: c.successLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.value,
    required this.label,
    required this.color,
    required this.background,
    required this.icon,
  });

  final String value;
  final String label;
  final Color color;
  final Color background;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: c.textPrimary,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ManageActionCard extends StatelessWidget {
  const _ManageActionCard({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final AppColors color;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: color.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: color.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (badge > 0) CountBadge(count: badge, color: color),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right_rounded, color: color.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
