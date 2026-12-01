// The three Shariah checks behind a stock's grade, each with a bar
// against its limit, plus the collapsible "why this grade" text.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'detail_style.dart';
import 'screening_logic.dart';

class ScreeningCard extends StatefulWidget {
  final CheckResult activity;
  final RatioCheck debt;
  final RatioCheck income;
  final String? reason;
  final String? asOf;

  const ScreeningCard({
    super.key,
    required this.activity,
    required this.debt,
    required this.income,
    this.reason,
    this.asOf,
  });

  @override
  State<ScreeningCard> createState() => _ScreeningCardState();
}

class _ScreeningCardState extends State<ScreeningCard> {
  bool _showWhy = false;

  @override
  Widget build(BuildContext context) {
    final s = DetailStyle.of(context);
    final reason = widget.reason?.trim() ?? '';
    return s.section(
      title: 'stockDetail.screening'.tr,
      trailing: widget.asOf == null
          ? null
          : Text('stockDetail.asOf'.trParams({'date': widget.asOf!}),
              style: TextStyle(color: s.muted, fontSize: 12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _ActivityRow(result: widget.activity, style: s),
        const SizedBox(height: 16),
        _RatioRow(label: 'stockDetail.debt'.tr, check: widget.debt, style: s),
        const SizedBox(height: 16),
        _RatioRow(label: 'stockDetail.income'.tr, check: widget.income, style: s),
        if (reason.isNotEmpty) ...[
          const SizedBox(height: 10),
          TextButton.icon(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => setState(() => _showWhy = !_showWhy),
            icon: Icon(_showWhy ? Icons.expand_less_rounded : Icons.expand_more_rounded),
            label: Text('stockDetail.why'.tr),
          ),
          if (_showWhy)
            Text(reason, style: TextStyle(color: s.muted, fontSize: 14, height: 1.55)),
        ],
      ]),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final CheckResult result;
  final DetailStyle style;
  const _ActivityRow({required this.result, required this.style});

  @override
  Widget build(BuildContext context) {
    final ok = result != CheckResult.fail;
    return Row(children: [
      Icon(result.icon, color: result.color, size: 22),
      const SizedBox(width: 10),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('stockDetail.activity'.tr,
              style: TextStyle(color: style.text, fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(ok ? 'stockDetail.activityPass'.tr : 'stockDetail.activityFail'.tr,
              style: TextStyle(color: style.muted, fontSize: 13)),
        ]),
      ),
    ]);
  }
}

class _RatioRow extends StatelessWidget {
  final String label;
  final RatioCheck check;
  final DetailStyle style;
  const _RatioRow({required this.label, required this.check, required this.style});

  @override
  Widget build(BuildContext context) {
    final color = check.result.color;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(check.result.icon, color: color, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label,
              style: TextStyle(color: style.text, fontSize: 15, fontWeight: FontWeight.w600)),
        ),
        Text(pct(check.value),
            style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w700)),
      ]),
      const SizedBox(height: 8),
      Padding(
        padding: const EdgeInsetsDirectional.only(start: 32),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: check.fill,
              minHeight: 8,
              backgroundColor: style.track,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          const SizedBox(height: 4),
          Text('stockDetail.limit'.trParams({'v': '${check.limit.toStringAsFixed(0)}%'}),
              style: TextStyle(color: style.muted, fontSize: 12)),
        ]),
      ),
    ]);
  }
}
