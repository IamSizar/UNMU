// Purification rate plus a small calculator: dividend in, amount to give
// away out.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../controllers/currency_controller.dart';
import '../../../theme/halal_fintech_theme.dart';
import 'detail_style.dart';
import 'screening_logic.dart';

class PurificationCard extends StatefulWidget {
  final double ratePercent;
  const PurificationCard({super.key, required this.ratePercent});

  @override
  State<PurificationCard> createState() => _PurificationCardState();
}

class _PurificationCardState extends State<PurificationCard> {
  final _dividend = TextEditingController();

  @override
  void dispose() {
    _dividend.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = DetailStyle.of(context);
    final amount = purificationAmount(double.tryParse(_dividend.text) ?? 0, widget.ratePercent);
    return s.section(
      title: 'stockDetail.purifyTitle'.tr,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('stockDetail.purifyBody'.trParams({'rate': pct(widget.ratePercent)}),
            style: TextStyle(color: s.muted, fontSize: 14, height: 1.5)),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _input(s)),
          const SizedBox(width: 12),
          Expanded(child: _result(s, amount)),
        ]),
      ]),
    );
  }

  Widget _input(DetailStyle s) => TextField(
        controller: _dividend,
        onChanged: (_) => setState(() {}),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
        style: TextStyle(color: s.text, fontSize: 16, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          labelText: 'stockDetail.dividend'.tr,
          prefixText: r'$',
          filled: true,
          fillColor: s.track,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      );

  Widget _result(DetailStyle s, double amount) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: HalalFintechTheme.halalGreen.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('stockDetail.toPurify'.tr, style: TextStyle(color: s.muted, fontSize: 12)),
          const SizedBox(height: 2),
          Text(CurrencyController.formatAmount(r'$', amount),
              style: const TextStyle(
                color: HalalFintechTheme.accentGreen,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              )),
        ]),
      );
}
