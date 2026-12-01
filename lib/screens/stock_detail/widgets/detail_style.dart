// Shared look for the stock detail sections: one card style, one set of
// text colors, light and dark.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/halal_fintech_theme.dart';
import 'screening_logic.dart';

class DetailStyle {
  final bool isDark;
  const DetailStyle(this.isDark);

  factory DetailStyle.of(BuildContext context) =>
      DetailStyle(Theme.of(context).brightness == Brightness.dark);

  Color get card => isDark ? HalalFintechTheme.cardDark : HalalFintechTheme.cardLight;
  Color get border => isDark ? HalalFintechTheme.cardBorderDark : HalalFintechTheme.cardBorderLight;
  Color get text => isDark ? HalalFintechTheme.textPrimaryDark : HalalFintechTheme.textPrimaryLight;
  Color get muted => isDark ? HalalFintechTheme.textSecondaryDark : HalalFintechTheme.textSecondaryLight;
  Color get track => isDark ? const Color(0xFF1E2A3A) : const Color(0xFFEEF2F7);

  BoxDecoration cardDecoration() => BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      );

  TextStyle get sectionTitle =>
      TextStyle(color: text, fontSize: 17, fontWeight: FontWeight.w700);

  /// A titled card used by every section below the hero.
  Widget section({required String title, required Widget child, Widget? trailing}) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text(title, style: sectionTitle)),
            if (trailing != null) trailing,
          ]),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

/// Color, icon and label for one check result.
extension CheckResultLook on CheckResult {
  Color get color => switch (this) {
        CheckResult.pass => HalalFintechTheme.halalGreen,
        CheckResult.warn => HalalFintechTheme.mixedYellow,
        CheckResult.fail => HalalFintechTheme.haramRed,
        CheckResult.unknown => HalalFintechTheme.unknownGray,
      };

  IconData get icon => switch (this) {
        CheckResult.pass => Icons.check_circle_rounded,
        CheckResult.warn => Icons.error_rounded,
        CheckResult.fail => Icons.cancel_rounded,
        CheckResult.unknown => Icons.help_rounded,
      };
}

/// Localized status word for a Shariah status code.
String statusLabel(String status) => switch (status.toUpperCase()) {
      'HALAL' => 'stockDetail.halal'.tr,
      'MIXED' => 'stockDetail.mixed'.tr,
      'HARAM' || 'NOT_HALAL' => 'stockDetail.haram'.tr,
      _ => 'stockDetail.unknown'.tr,
    };

/// Percent with two decimals, or a dash when unknown.
String pct(double? v) => v == null ? '–' : '${v.toStringAsFixed(2)}%';
