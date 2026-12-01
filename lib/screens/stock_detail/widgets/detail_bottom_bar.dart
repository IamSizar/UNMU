// Sticky bottom actions on the stock detail screen.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/halal_fintech_theme.dart';
import 'detail_style.dart';

class DetailBottomBar extends StatelessWidget {
  final bool inWatchlist;
  final VoidCallback onWatchlist;
  final VoidCallback onCertificate;

  const DetailBottomBar({
    super.key,
    required this.inWatchlist,
    required this.onWatchlist,
    required this.onCertificate,
  });

  @override
  Widget build(BuildContext context) {
    final s = DetailStyle.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: s.card,
        border: Border(top: BorderSide(color: s.border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(children: [
          Expanded(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: inWatchlist ? s.track : HalalFintechTheme.accentGreen,
                foregroundColor: inWatchlist ? s.text : Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: onWatchlist,
              icon: Icon(inWatchlist ? Icons.star_rounded : Icons.star_outline_rounded),
              label: Text(inWatchlist ? 'stockDetail.inWatchlist'.tr : 'stockDetail.addWatchlist'.tr),
            ),
          ),
          const SizedBox(width: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 50),
              foregroundColor: s.text,
              side: BorderSide(color: s.border),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: onCertificate,
            icon: const Icon(Icons.workspace_premium_outlined),
            label: Text('stockDetail.certificate'.tr),
          ),
        ]),
      ),
    );
  }
}
