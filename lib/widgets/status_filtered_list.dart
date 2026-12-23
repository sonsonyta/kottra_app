import 'package:flutter/material.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/screens/management/management_widgets.dart';
import 'package:kottra_app/screens/tabs/tab_colors.dart';

/// A list of requests under a row of status chips (All, Pending, …), each with
/// its count. Used by every request list, for employees and managers.
class StatusFilteredList<T> extends StatefulWidget {
  const StatusFilteredList({
    super.key,
    required this.items,
    required this.statuses,
    required this.statusOf,
    required this.itemBuilder,
  });

  final List<T> items;

  /// Raw status values to offer (e.g. `Pending`), in display order.
  final List<String> statuses;
  final String Function(T item) statusOf;
  final Widget Function(BuildContext context, T item) itemBuilder;

  @override
  State<StatusFilteredList<T>> createState() => _StatusFilteredListState<T>();
}

class _StatusFilteredListState<T> extends State<StatusFilteredList<T>>
    with AutomaticKeepAliveClientMixin {
  /// The status shown, or null for all of them.
  String? _selected;

  /// Keeps the chosen filter when swiping between the manager's request tabs.
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    final counts = <String, int>{};
    for (final item in widget.items) {
      counts.update(widget.statusOf(item), (n) => n + 1, ifAbsent: () => 1);
    }
    final selected = _selected;
    final visible = selected == null
        ? widget.items
        : widget.items.where((i) => widget.statusOf(i) == selected).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            spacing: 8,
            children: [
              _chip(null, l10n.filterAll, widget.items.length),
              for (final status in widget.statuses)
                _chip(
                  status,
                  localizedStatus(l10n, status),
                  counts[status] ?? 0,
                ),
            ],
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? EmptyState(
                  icon: Icons.filter_list_off_rounded,
                  message: l10n.noMatchingRequests,
                )
              : ListView.separated(
                  // A new list per filter, so each starts at the top.
                  key: ValueKey(selected),
                  padding: EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    16 + MediaQuery.paddingOf(context).bottom,
                  ),
                  itemCount: visible.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) =>
                      widget.itemBuilder(context, visible[i]),
                ),
        ),
      ],
    );
  }

  Widget _chip(String? status, String label, int count) {
    final c = appColors(context);
    final isSelected = _selected == status;
    return ChoiceChip(
      label: Text('$label ($count)'),
      selected: isSelected,
      showCheckmark: false,
      selectedColor: c.primary,
      backgroundColor: c.surface,
      side: BorderSide(color: isSelected ? c.primary : c.divider),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: isSelected ? Colors.white : c.textPrimary,
      ),
      onSelected: (_) => setState(() => _selected = status),
    );
  }
}
