import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:halalstocks/screens/stock_detail/widgets/grade_hero.dart';
import 'package:halalstocks/screens/stock_detail/widgets/screening_card.dart';
import 'package:halalstocks/screens/stock_detail/widgets/screening_logic.dart';

Widget _wrap(Widget w) => GetMaterialApp(home: Scaffold(body: SingleChildScrollView(child: w)));

void main() {
  testWidgets('screening card shows all three checks with values', (t) async {
    await t.pumpWidget(_wrap(ScreeningCard(
      activity: CheckResult.pass,
      debt: debtCheck(4.94),
      income: incomeCheck(0.66),
      reason: 'Low debt and income.',
    )));
    expect(find.text('stockDetail.activity'), findsOneWidget);
    expect(find.text('stockDetail.debt'), findsOneWidget);
    expect(find.text('stockDetail.income'), findsOneWidget);
    expect(find.text('4.94%'), findsOneWidget);
    expect(find.text('0.66%'), findsOneWidget);
    expect(find.text('Low debt and income.'), findsNothing);
    await t.tap(find.text('stockDetail.why'));
    await t.pump();
    expect(find.text('Low debt and income.'), findsOneWidget);
  });

  testWidgets('grade hero shows the grade letter', (t) async {
    await t.pumpWidget(_wrap(const GradeHero(
      name: 'Sample Co',
      ticker: 'SMPL',
      exchange: 'NASDAQ',
      logo: SizedBox(),
      status: 'HALAL',
      grade: 'A',
      checksPassed: 3,
    )));
    expect(find.text('A'), findsOneWidget);
    expect(find.text('SMPL · NASDAQ'), findsOneWidget);
  });
}
