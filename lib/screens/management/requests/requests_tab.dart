import 'package:flutter/material.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/screens/management/management_widgets.dart';
import 'package:kottra_app/screens/management/requests/advance_requests_view.dart';
import 'package:kottra_app/screens/management/requests/early_leave_requests_view.dart';
import 'package:kottra_app/screens/management/requests/late_excuse_requests_view.dart';
import 'package:kottra_app/screens/management/requests/leave_requests_view.dart';
import 'package:kottra_app/screens/tabs/tab_colors.dart';
import 'package:kottra_app/view_models/store_management_view_model.dart';

class ManagementRequestsTab extends StatefulWidget {
  const ManagementRequestsTab({super.key, required this.viewModel});

  final StoreManagementViewModel viewModel;

  @override
  State<ManagementRequestsTab> createState() => _ManagementRequestsTabState();
}

class _ManagementRequestsTabState extends State<ManagementRequestsTab>
    with SingleTickerProviderStateMixin {
  final List<RequestsSection> _sections = RequestsSection.enabled;
  late final TabController _tabController;

  StoreManagementViewModel get _viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: _sections.length,
      initialIndex: _sections.indexOf(_viewModel.requestsSection),
      vsync: this,
    )..addListener(_onTabChanged);
    _viewModel.addListener(_showSelectedSection);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_showSelectedSection);
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    _viewModel.onRequestsSectionChanged(_sections[_tabController.index]);
  }

  /// Follows a section picked elsewhere, such as a card on the Home tab.
  void _showSelectedSection() {
    final index = _sections.indexOf(_viewModel.requestsSection);
    if (index != _tabController.index) _tabController.index = index;
  }

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: c.background,
      appBar: managementAppBar(
        context,
        l10n.requests,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          dividerColor: Colors.transparent,
          labelPadding: const EdgeInsets.symmetric(horizontal: 4),
          tabs: [
            for (final section in _sections)
              switch (section) {
                RequestsSection.leave => TabWithBadge(
                  label: l10n.leave,
                  count: _viewModel.pendingLeaveCount,
                  color: c,
                ),
                RequestsSection.late => TabWithBadge(
                  label: l10n.late,
                  count: _viewModel.pendingLateExcuseCount,
                  color: c,
                ),
                RequestsSection.earlyLeave => TabWithBadge(
                  label: l10n.earlyLeaveTab,
                  count: _viewModel.pendingEarlyLeaveCount,
                  color: c,
                ),
                RequestsSection.advance => TabWithBadge(
                  label: l10n.advance,
                  count: _viewModel.pendingAdvanceCount,
                  color: c,
                ),
              },
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          for (final section in _sections)
            switch (section) {
              RequestsSection.leave => LeaveRequestsView(viewModel: _viewModel),
              RequestsSection.late => LateExcuseRequestsView(
                viewModel: _viewModel,
              ),
              RequestsSection.earlyLeave => EarlyLeaveRequestsView(
                viewModel: _viewModel,
              ),
              RequestsSection.advance => AdvanceRequestsView(
                viewModel: _viewModel,
              ),
            },
        ],
      ),
    );
  }
}
