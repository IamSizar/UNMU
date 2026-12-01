import 'package:flutter_test/flutter_test.dart';
import 'package:halalstocks/screens/stock_detail/widgets/screening_logic.dart';

void main() {
  group('ratio checks (backend rules.go thresholds)', () {
    test('debt: <=30 pass, 30-33 warn, >33 fail', () {
      expect(debtCheck(4.94).result, CheckResult.pass);
      expect(debtCheck(31).result, CheckResult.warn);
      expect(debtCheck(40).result, CheckResult.fail);
      expect(debtCheck(null).result, CheckResult.unknown);
    });
    test('non-halal income: <=5 pass, 5-10 warn, >10 fail', () {
      expect(incomeCheck(0.66).result, CheckResult.pass);
      expect(incomeCheck(7).result, CheckResult.warn);
      expect(incomeCheck(12).result, CheckResult.fail);
    });
    test('bar fill is ratio / limit, clamped to 0..1', () {
      expect(debtCheck(15).fill, closeTo(0.5, 1e-9));
      expect(debtCheck(90).fill, 1.0);
      expect(incomeCheck(-1).fill, 0.0);
    });
  });

  group('business activity', () {
    test('passes unless the stock is haram with both ratios in limits', () {
      expect(activityCheck('HALAL', 4, 1), CheckResult.pass);
      expect(activityCheck('MIXED', 31, 1), CheckResult.pass);
      expect(activityCheck('HARAM', 4, 1), CheckResult.fail);
      expect(activityCheck('HARAM', 40, 1), CheckResult.pass);
      expect(activityCheck('UNKNOWN', null, null), CheckResult.unknown);
    });
  });

  test('passed checks count', () {
    expect(passedCount([CheckResult.pass, CheckResult.warn, CheckResult.pass]), 2);
  });

  test('purification amount = dividend x rate%', () {
    expect(purificationAmount(1000, 0.66), closeTo(6.6, 1e-9));
    expect(purificationAmount(0, 3), 0);
    expect(purificationAmount(500, null), 0);
  });
}
