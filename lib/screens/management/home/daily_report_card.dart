import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/screens/tabs/tab_colors.dart';
import 'package:kottra_app/view_models/daily_report_view_model.dart';
import 'package:kottra_app/widgets/stat_card.dart';

/// Riel has no decimals in use; dollars show cents.
String formatMoney(double amount, String currency) => currency == 'KHR'
    ? NumberFormat.currency(
        locale: 'en',
        symbol: '៛',
        decimalDigits: 0,
      ).format(amount)
    : NumberFormat.currency(
        locale: 'en',
        symbol: r'$',
        decimalDigits: 2,
      ).format(amount);

/// A Home card for one day's report: title, refresh button, loading and error
/// states, then [builder]'s content. Takes no space when the user's role may
/// not see the report, so it brings its own gap below.
class DailyReportCard<T extends Object> extends StatelessWidget {
  const DailyReportCard({
    super.key,
    required this.viewModel,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.refreshTooltip,
    required this.errorText,
    required this.builder,
  });

  final DailyReportViewModel<T> viewModel;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String refreshTooltip;
  final String errorText;
  final Widget Function(BuildContext context, T report) builder;

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (viewModel.isDenied) return const SizedBox.shrink();
        final report = viewModel.report;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconTile(
                    icon: icon,
                    color: iconColor,
                    background: iconBackground,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  if (viewModel.isLoading)
                    const SizedBox.square(
                      dimension: 48,
                      child: Padding(
                        padding: EdgeInsets.all(15),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else
                    IconButton(
                      icon: Icon(
                        Icons.refresh_rounded,
                        size: 20,
                        color: c.textSecondary,
                      ),
                      tooltip: refreshTooltip,
                      onPressed: viewModel.refresh,
                    ),
                ],
              ),
              if (viewModel.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 8, right: 8),
                  child: Text(
                    errorText,
                    style: TextStyle(fontSize: 13, color: c.error),
                  ),
                ),
              if (report != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8, right: 8),
                  child: builder(context, report),
                )
              // Keeps the card from jumping while the first numbers load.
              else if (viewModel.isLoading)
                const SizedBox(height: 120),
            ],
          ),
        );
      },
    );
  }
}

/// The card's main amount, with its label above and the day before's below.
class DailyReportTotal extends StatelessWidget {
  const DailyReportTotal({
    super.key,
    required this.label,
    required this.amount,
    required this.previousAmount,
  });

  final String label;
  final String amount;
  final String previousAmount;

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    final small = TextStyle(fontSize: 12, color: c.textSecondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: small),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            amount,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: c.textPrimary,
            ),
          ),
        ),
        Text(
          AppLocalizations.of(context)!.previousDayAmount(previousAmount),
          style: small,
        ),
      ],
    );
  }
}
