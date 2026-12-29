import 'package:flutter_test/flutter_test.dart';
import 'package:yemen_law/services/court_fees_engine.dart';
void main() {
  test('fixed fee amounts and legal articles', () {
    expect(ruleFor(CourtFeeKind.appeal).amountYER, 1000);
    expect(ruleFor(CourtFeeKind.appeal).article, 24);
    expect(ruleFor(CourtFeeKind.reconsideration).amountYER, 2000);
    expect(ruleFor(CourtFeeKind.executionRequest).amountYER, 200);
    expect(ruleFor(CourtFeeKind.certifiedCopy).amountYER, 50);
  });
  test('all fee rules have a positive amount and valid article', () {
    for (final r in courtFeeRules) {
      expect(r.amountYER, greaterThan(0));
      expect(r.article, inInclusiveRange(1, 37));
      expect(r.label, isNotEmpty);
    }
  });
}
