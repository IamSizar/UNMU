// Lower stock detail sections in the shared card style: stock info,
// About (collapsible), zakat and analyst ratings.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../controllers/currency_controller.dart';
import '../../../theme/halal_fintech_theme.dart';
import 'detail_style.dart';

/// Label/value rows such as Country, Sector, Market cap.
class StockInfoCard extends StatelessWidget {
  final List<MapEntry<String, String>> rows;
  const StockInfoCard({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    final s = DetailStyle.of(context);
    return s.section(
      title: 'stock.information'.tr,
      child: Column(children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) Divider(height: 20, color: s.border),
          Row(children: [
            Text(rows[i].key, style: TextStyle(color: s.muted, fontSize: 14)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(rows[i].value,
                  textAlign: TextAlign.end,
                  style: TextStyle(color: s.text, fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ]),
        ],
      ]),
    );
  }
}

/// Company description, collapsed to four lines.
class AboutCard extends StatefulWidget {
  final String text;
  const AboutCard({super.key, required this.text});

  @override
  State<AboutCard> createState() => _AboutCardState();
}

class _AboutCardState extends State<AboutCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final s = DetailStyle.of(context);
    return s.section(
      title: 'stockDetail.about'.tr,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.text,
            maxLines: _open ? null : 4,
            overflow: _open ? null : TextOverflow.ellipsis,
            style: TextStyle(color: s.muted, fontSize: 14, height: 1.55)),
        TextButton(
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          onPressed: () => setState(() => _open = !_open),
          child: Text(_open ? 'stockDetail.showLess'.tr : 'stockDetail.showMore'.tr),
        ),
      ]),
    );
  }
}

/// Whether the company pays zakat, plus 2.5% of an amount the user types.
class ZakatCard extends StatefulWidget {
  final bool paysZakat;
  const ZakatCard({super.key, required this.paysZakat});

  @override
  State<ZakatCard> createState() => _ZakatCardState();
}

class _ZakatCardState extends State<ZakatCard> {
  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = DetailStyle.of(context);
    final pays = widget.paysZakat;
    final color = pays ? HalalFintechTheme.halalGreen : HalalFintechTheme.mixedYellow;
    final zakat = (double.tryParse(_amount.text) ?? 0) * 0.025;
    return s.section(
      title: 'stock.zakatInformation'.tr,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(pays ? Icons.check_circle_rounded : Icons.info_rounded, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(pays ? 'stock.companyPaysZakat'.tr : 'stock.companyDoesNotPayZakat'.tr,
                style: TextStyle(color: s.text, fontSize: 15, fontWeight: FontWeight.w600)),
          ),
        ]),
        const SizedBox(height: 14),
        TextField(
          controller: _amount,
          onChanged: (_) => setState(() {}),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
          style: TextStyle(color: s.text, fontSize: 16, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            labelText: 'stock.enterInvestmentAmount'.tr,
            prefixText: r'$',
            filled: true,
            fillColor: s.track,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
        if (zakat > 0) ...[
          const SizedBox(height: 12),
          Row(children: [
            Text('${'stock.zakatAmount'.tr} (2.5%)', style: TextStyle(color: s.muted, fontSize: 14)),
            const Spacer(),
            Text(CurrencyController.formatAmount(r'$', zakat),
                style: const TextStyle(
                    color: HalalFintechTheme.accentGreen, fontSize: 18, fontWeight: FontWeight.w700)),
          ]),
        ],
      ]),
    );
  }
}

/// Third-party analyst opinions, shown as reported.
class AnalystCard extends StatelessWidget {
  final List<Map<String, dynamic>> ratings;
  const AnalystCard({super.key, required this.ratings});

  static (Color, IconData, String) _look(String rating) => switch (rating.toUpperCase()) {
        'BUY' => (HalalFintechTheme.halalGreen, Icons.trending_up_rounded, 'stock.ratingBuy'.tr),
        'SELL' => (HalalFintechTheme.haramRed, Icons.trending_down_rounded, 'stock.ratingSell'.tr),
        'HOLD' => (HalalFintechTheme.mixedYellow, Icons.trending_flat_rounded, 'stock.ratingHold'.tr),
        _ => (HalalFintechTheme.unknownGray, Icons.remove_rounded, rating),
      };

  @override
  Widget build(BuildContext context) {
    final s = DetailStyle.of(context);
    return s.section(
      title: 'stock.analystRatings'.tr,
      child: Column(children: [
        for (final r in ratings) _row(s, r),
      ]),
    );
  }

  Widget _row(DetailStyle s, Map<String, dynamic> r) {
    final (color, icon, label) = _look(r['rating']?.toString() ?? '');
    final target = r['target_price'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color, size: 18)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(r['analyst_name']?.toString() ?? 'stock.analystName'.tr,
              style: TextStyle(color: s.text, fontSize: 15, fontWeight: FontWeight.w600)),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          if (target is num)
            Text('${'stock.target'.tr}: ${CurrencyController.formatAmount(r'$', target.toDouble())}',
                style: TextStyle(color: s.muted, fontSize: 12)),
        ]),
      ]),
    );
  }
}
