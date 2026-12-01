// Compact two-column grid of a stock's key fundamentals.
import 'package:flutter/material.dart';

import 'detail_style.dart';

class FundamentalsGrid extends StatelessWidget {
  final String title;

  /// Label → already formatted value, in display order.
  final List<MapEntry<String, String>> items;

  const FundamentalsGrid({super.key, required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    final s = DetailStyle.of(context);
    return s.section(
      title: title,
      child: LayoutBuilder(builder: (context, c) {
        final w = (c.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [for (final e in items) _tile(s, e, w)],
        );
      }),
    );
  }

  Widget _tile(DetailStyle s, MapEntry<String, String> e, double width) => Container(
        width: width,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: s.track, borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(e.key,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: s.muted, fontSize: 12)),
          const SizedBox(height: 4),
          Text(e.value,
              style: TextStyle(color: s.text, fontSize: 16, fontWeight: FontWeight.w700)),
        ]),
      );
}

/// Large money values as $259.47B / $12.80M / $950.0K.
String compactMoney(num? v) {
  if (v == null) return '–';
  final a = v.abs();
  final sign = v < 0 ? '-' : '';
  if (a >= 1e12) return '$sign\$${(a / 1e12).toStringAsFixed(2)}T';
  if (a >= 1e9) return '$sign\$${(a / 1e9).toStringAsFixed(2)}B';
  if (a >= 1e6) return '$sign\$${(a / 1e6).toStringAsFixed(2)}M';
  if (a >= 1e3) return '$sign\$${(a / 1e3).toStringAsFixed(1)}K';
  return '$sign\$${a.toStringAsFixed(0)}';
}
