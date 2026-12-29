import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yemen_law/screens/court_fees_screen.dart';

void main() {
  testWidgets('calculates a value-based civil claim', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: CourtFeesScreen()),
    );

    await tester.enterText(find.byType(TextField).first, '15000000');
    await tester.ensureVisible(find.text('احسب الرسم'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('احسب الرسم'));
    await tester.pumpAndSettle();

    expect(find.text('125,000 ريال يمني'), findsOneWidget);
    expect(find.textContaining('المادة (5)'), findsOneWidget);
  });

  testWidgets('shows the fixed non-valued claim fee and its article', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: CourtFeesScreen()),
    );

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('رسم ثابت أو إجراء قضائي').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('اعرض الرسم'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اعرض الرسم'));
    await tester.pumpAndSettle();

    expect(find.text('5,000 ريال يمني'), findsOneWidget);
    expect(find.textContaining('المادة (10)'), findsOneWidget);
  });
}
