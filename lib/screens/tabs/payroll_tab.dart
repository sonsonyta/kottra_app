import 'package:flutter/material.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/screens/tabs/shared_widgets.dart';
import 'package:kottra_app/screens/tabs/tab_colors.dart';
import 'package:kottra_app/screens/tabs/tab_helpers.dart';
import 'package:kottra_app/view_models/main_view_model.dart';

class PayrollTab extends StatelessWidget {
  const PayrollTab({super.key, required this.viewModel});

  final MainViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final payslips = viewModel.payslips;
    final latest = payslips.isNotEmpty ? payslips.first : null;
    final history = payslips.skip(latest != null ? 1 : 0).toList();

    return CustomScrollView(
      slivers: [
        _buildHeader(context),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            16,
            20,
            16,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              if (latest != null) ...[
                _LatestPayslipCard(payslip: latest),
                const SizedBox(height: 24),
              ] else
                const _EmptyPayslipState(),
              if (history.isNotEmpty) ...[
                SectionHeader(title: l.payslipHistory),
                const SizedBox(height: 12),
                ...history.map(
                  (p) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _PayslipListItem(payslip: p),
                  ),
                ),
              ],
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    final c = appColors(context);
    return SliverAppBar(
      pinned: true,
      backgroundColor: c.primary,
      elevation: 0,
      title: Text(
        AppLocalizations.of(context)!.payroll,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 20,
        ),
      ),
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [c.primaryDark, c.primary],
          ),
        ),
      ),
    );
  }
}

class _LatestPayslipCard extends StatelessWidget {
  const _LatestPayslipCard({required this.payslip});

  final HRPayslip payslip;

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    final l = AppLocalizations.of(context)!;
    final currency = payslip.currency.value;
    final isPaid = payslip.status == PayslipStatus.paid;
    final isPreview = payslip.status == PayslipStatus.pending;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.primaryDark, c.primary],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: c.shadowStrong,
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                isPreview ? l.currentDeductions : l.latestPayslip,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isPaid ? l.payslipPaid : l.payslipPending,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l.payrollRunNumber(payslip.payrollRunId),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isPaid && payslip.paidDate != null
                ? l.paidOnDate(fmtDateFull(payslip.paidDate!))
                : isPreview
                ? l.previewFinalizedNote
                : l.awaitingPayment,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _PayslipFigure(
                  label: l.earnings,
                  value: fmtMoney(payslip.grossEarnings, currency),
                ),
              ),
              if (!isPreview || payslip.totalDeductions > 0)
                Expanded(
                  child: _PayslipFigure(
                    label: l.deductions,
                    value: fmtMoney(payslip.totalDeductions, currency),
                  ),
                ),
              Expanded(
                child: _PayslipFigure(
                  label: l.netPay,
                  value: fmtMoney(payslip.netSalary, currency),
                  highlight: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 14),
          _BreakdownGroup(
            title: l.earnings,
            rows: [
              _BreakdownRow(label: l.basicSalary, value: payslip.basicSalary),
              _BreakdownRow(label: l.overtime, value: payslip.overtimePay),
              if (payslip.holidayPay > 0)
                _BreakdownRow(
                  label: l.holidayWorkPay,
                  value: payslip.holidayPay,
                  note: l.holidayDaysWorkedNote(payslip.holidayDaysWorked),
                ),
              _BreakdownRow(
                label: l.bonuses,
                value: payslip.bonuses,
                note: payslip.bonusNote,
              ),
              _BreakdownRow(
                label: l.allowances,
                value: payslip.allowances,
                note: payslip.allowanceNote,
              ),
            ],
            currency: currency,
          ),
          if (!isPreview || payslip.totalDeductions > 0) ...[
            const SizedBox(height: 12),
            _BreakdownGroup(
              title: l.deductions,
              rows: [
                _BreakdownRow(label: l.tax, value: payslip.tax),
                _BreakdownRow(
                  label: l.leaveDeductionLabel,
                  value: payslip.leaveDeduction,
                ),
                _BreakdownRow(
                  label: l.otherDeduction,
                  value: payslip.otherDeductions,
                ),
                if (payslip.missedCheckOutDeduction > 0)
                  _BreakdownRow(
                    label: l.missedCheckOut,
                    value: payslip.missedCheckOutDeduction,
                  ),
                if (payslip.nssfContribution > 0)
                  _BreakdownRow(
                    label: l.nssfPension,
                    value: payslip.nssfContribution,
                  ),
                if (payslip.customDeduction > 0)
                  _BreakdownRow(
                    label: l.otherDeduction,
                    value: payslip.customDeduction,
                    note: payslip.customDeductionNote,
                  ),
                if (payslip.advanceDeduction > 0)
                  _BreakdownRow(
                    label: l.advance,
                    value: payslip.advanceDeduction,
                  ),
              ],
              currency: currency,
            ),
          ],
          if (isPreview) ...[
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: Colors.white70,
                  size: 15,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.payslipProvisionalNote,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _BreakdownGroup extends StatelessWidget {
  const _BreakdownGroup({
    required this.title,
    required this.rows,
    required this.currency,
  });

  final String title;
  final List<_BreakdownRow> rows;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        ...rows.map(
          (r) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.label,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (r.note != null && r.note!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2, right: 8),
                          child: Text(
                            r.note!,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 10.5,
                              fontStyle: FontStyle.italic,
                              height: 1.3,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  fmtMoney(r.value, currency),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BreakdownRow {
  const _BreakdownRow({required this.label, required this.value, this.note});
  final String label;
  final double value;
  final String? note;
}

class _PayslipFigure extends StatelessWidget {
  const _PayslipFigure({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: highlight
                ? Colors.white
                : Colors.white.withValues(alpha: 0.9),
            fontSize: highlight ? 18 : 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _PayslipListItem extends StatelessWidget {
  const _PayslipListItem({required this.payslip});

  final HRPayslip payslip;

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    final l = AppLocalizations.of(context)!;
    final isPaid = payslip.status == PayslipStatus.paid;
    final currency = payslip.currency.value;

    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: c.infoLight,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(Icons.payments_rounded, color: c.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.payrollRunNumber(payslip.payrollRunId),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isPaid && payslip.paidDate != null
                      ? fmtDateShort(payslip.paidDate!)
                      : l.pendingPayment,
                  style: TextStyle(
                    fontSize: 12,
                    color: c.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                fmtMoney(payslip.netSalary, currency),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isPaid ? c.successLight : c.warningLight,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isPaid ? l.payslipPaid : l.payslipPending,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: isPaid ? c.success : c.warning,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyPayslipState extends StatelessWidget {
  const _EmptyPayslipState();

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    final l = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: c.infoLight,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: Icon(Icons.receipt_long_rounded, color: c.primary, size: 28),
          ),
          const SizedBox(height: 14),
          Text(
            l.noPayslipsYet,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l.payslipsWillAppearHere,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: c.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
