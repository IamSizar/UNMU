// Pure logic behind the stock detail screening card. Thresholds mirror
// backend/internal/shariah/rules.go DefaultThresholds.

enum CheckResult { pass, warn, fail, unknown }

/// One ratio check: the measured value, its limit and how full the bar is.
class RatioCheck {
  final double? value;
  final double limit;
  final CheckResult result;
  const RatioCheck(this.value, this.limit, this.result);

  /// Bar fill as value / limit, clamped to 0..1.
  double get fill {
    final v = value;
    if (v == null) return 0;
    return (v / limit).clamp(0.0, 1.0);
  }
}

const double kDebtLimit = 30, kDebtFail = 33;
const double kIncomeLimit = 5, kIncomeFail = 10;

CheckResult _grade(double? v, double limit, double fail) {
  if (v == null) return CheckResult.unknown;
  if (v <= limit) return CheckResult.pass;
  if (v <= fail) return CheckResult.warn;
  return CheckResult.fail;
}

/// Debt to total assets: <=30% passes, up to 33% is mixed, above fails.
RatioCheck debtCheck(double? ratio) =>
    RatioCheck(ratio, kDebtLimit, _grade(ratio, kDebtLimit, kDebtFail));

/// Non-halal income to revenue: <=5% passes, up to 10% is mixed.
RatioCheck incomeCheck(double? ratio) =>
    RatioCheck(ratio, kIncomeLimit, _grade(ratio, kIncomeLimit, kIncomeFail));

/// The API has no business-activity flag: a HARAM stock whose two ratios
/// are both within the fail limits must have failed on its business.
CheckResult activityCheck(String status, double? debt, double? income) {
  switch (status.toUpperCase()) {
    case 'HALAL':
    case 'MIXED':
      return CheckResult.pass;
    case 'HARAM':
    case 'NOT_HALAL':
      final ratiosOk = (debt ?? 0) <= kDebtFail && (income ?? 0) <= kIncomeFail;
      return ratiosOk ? CheckResult.fail : CheckResult.pass;
    default:
      return CheckResult.unknown;
  }
}

/// How many of [results] passed.
int passedCount(Iterable<CheckResult> results) =>
    results.where((r) => r == CheckResult.pass).length;

/// Amount to give away from a dividend, given the purification rate in %.
double purificationAmount(double dividend, double? ratePercent) {
  if (ratePercent == null || dividend <= 0) return 0;
  return dividend * ratePercent / 100;
}
