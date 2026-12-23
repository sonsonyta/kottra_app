import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/models/daily_sales.dart';
import 'package:kottra_app/screens/management/home/daily_report_card.dart';
import 'package:kottra_app/screens/tabs/tab_colors.dart';
import 'package:kottra_app/view_models/daily_report_view_model.dart';

/// The store's POS sales for the day picked on Home.
class DailySalesCard extends StatelessWidget {
  const DailySalesCard({super.key, required this.viewModel});

  final DailyReportViewModel<DailySalesReport> viewModel;

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    final l10n = AppLocalizations.of(context)!;
    return DailyReportCard<DailySalesReport>(
      viewModel: viewModel,
      icon: Icons.point_of_sale_rounded,
      iconColor: c.success,
      iconBackground: c.successLight,
      title: l10n.dailySales,
      refreshTooltip: l10n.dailySalesRefresh,
      errorText: l10n.dailySalesError,
      builder: (context, report) {
        String money(double amount) => formatMoney(amount, report.currency);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DailyReportTotal(
              label: l10n.netSales,
              amount: money(report.day.net),
              previousAmount: money(report.previousDay.net),
            ),
            Divider(height: 24, color: c.divider),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                _Figure(label: l10n.grossSales, value: money(report.day.gross)),
                _Figure(
                  label: l10n.salesDiscount,
                  value: money(report.day.discount),
                ),
                _Figure(
                  label: l10n.salesBills,
                  value: NumberFormat.decimalPattern(
                    'en',
                  ).format(report.day.bills),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: c.textSecondary)),
          const SizedBox(height: 2),
          // Large riel amounts shrink rather than wrap.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
