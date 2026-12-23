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
        final paid = report.day.paid;
        final unpaid = report.day.unpaid;
        final bills = _Figure(
          label: l10n.salesBills,
          value: NumberFormat.decimalPattern('en').format(report.day.bills),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DailyReportTotal(
              label: l10n.netSales,
              amount: money(report.day.net),
              previousAmount: money(report.previousDay.net),
            ),
            Divider(height: 24, color: c.divider),
            if (paid != null && unpaid != null) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  _Figure(
                    label: l10n.salesPaid,
                    value: money(paid),
                    color: c.success,
                  ),
                  _Figure(
                    label: l10n.salesUnpaid,
                    value: money(unpaid),
                    color: unpaid > 0 ? c.error : null,
                  ),
                  bills,
                ],
              ),
              const SizedBox(height: 12),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                _Figure(label: l10n.grossSales, value: money(report.day.gross)),
                _Figure(
                  label: l10n.salesDiscount,
                  value: money(report.day.discount),
                ),
                // Keeps the columns lined up with the row above.
                if (paid != null) const Spacer() else bills,
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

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
                color: color ?? c.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
