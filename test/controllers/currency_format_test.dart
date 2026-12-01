import 'package:flutter_test/flutter_test.dart';
import 'package:halalstocks/controllers/currency_controller.dart';

void main() {
  test('dollar amounts get grouping and no gap after the symbol', () {
    expect(CurrencyController.formatAmount('\$', 1125), '\$1,125.00');
    expect(CurrencyController.formatAmount('\$', 45000.5), '\$45,000.50');
    expect(CurrencyController.formatAmount('\$', 0), '\$0.00');
  });

  test('Arabic currency symbols keep a space and Western digits', () {
    expect(CurrencyController.formatAmount('ر.س', 2500), 'ر.س 2,500.00');
  });
}
