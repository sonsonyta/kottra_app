import 'package:flutter/material.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/models/daily_expenses.dart';
import 'package:kottra_app/screens/management/home/daily_report_card.dart';
import 'package:kottra_app/screens/management/management_widgets.dart';
import 'package:kottra_app/screens/tabs/tab_colors.dart';
import 'package:kottra_app/view_models/daily_report_view_model.dart';

/// Expenses recorded in the POS for the day picked on Home, with the largest
/// categories.
class DailyExpensesCard extends StatelessWidget {
  const DailyExpensesCard({super.key, required this.viewModel});

  final DailyReportViewModel<DailyExpensesReport> viewModel;

  static const int _maxCategories = 3;

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    final l10n = AppLocalizations.of(context)!;
    final isKhmer = dateLocale(context) == 'km';
    return DailyReportCard<DailyExpensesReport>(
      viewModel: viewModel,
      icon: Icons.receipt_long_rounded,
      iconColor: c.warning,
      iconBackground: c.warningLight,
      title: l10n.dailyExpenses,
      refreshTooltip: l10n.dailyExpensesRefresh,
      errorText: l10n.dailyExpensesError,
      builder: (context, report) {
        String money(double amount) => formatMoney(amount, report.currency);
        final categories = report.day.categories;
        // The rest are added up, so the rows always match the total.
        final rest = categories
            .skip(_maxCategories)
            .fold(0.0, (sum, category) => sum + category.total);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DailyReportTotal(
              label: l10n.totalExpenses,
              amount: money(report.day.total),
              previousAmount: money(report.previousDay.total),
            ),
            if (categories.isNotEmpty) ...[
              Divider(height: 24, color: c.divider),
              for (final category in categories.take(_maxCategories))
                _CategoryRow(
                  label: isKhmer ? category.nameKhmer : category.name,
                  value: money(category.total),
                ),
              if (categories.length > _maxCategories)
                _CategoryRow(label: l10n.expensesTheRest, value: money(rest)),
            ],
          ],
        );
      },
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: c.textSecondary),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
