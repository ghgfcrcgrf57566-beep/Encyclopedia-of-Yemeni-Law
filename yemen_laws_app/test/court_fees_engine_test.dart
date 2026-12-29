import 'package:flutter_test/flutter_test.dart';
import 'package:yemen_law/services/court_fees_engine.dart';

void main() {
  group('Fixed fees under the amended law', () {
    test('execution, copies, and procedural fees use amended articles', () {
      expect(ruleFor(CourtFeeKind.executionRequest).amountYER, 1000);
      expect(ruleFor(CourtFeeKind.executionRequest).article, 19);
      expect(ruleFor(CourtFeeKind.executionObjection).amountYER, 5000);
      expect(ruleFor(CourtFeeKind.executionObjection).article, 19);
      expect(ruleFor(CourtFeeKind.certifiedCopy).amountYER, 50);
      expect(ruleFor(CourtFeeKind.certifiedCopy).article, 16);
      expect(ruleFor(CourtFeeKind.nonValuableClaim).amountYER, 5000);
      expect(ruleFor(CourtFeeKind.nonValuableClaim).article, 10);
    });

    test('appeals and exemptions have correct legal basis', () {
      expect(ruleFor(CourtFeeKind.appeal).amountYER, 1000);
      expect(ruleFor(CourtFeeKind.reconsideration).amountYER, 2000);
      expect(ruleFor(CourtFeeKind.alimonyExempt).exempt, isTrue);
      expect(ruleFor(CourtFeeKind.remandWithoutNewFee).amountYER, 0);
    });

    test('all fee entries have a valid article and non-negative amount', () {
      for (final rule in courtFeeRules) {
        expect(rule.amountYER, greaterThanOrEqualTo(0), reason: rule.label);
        expect(rule.article, inInclusiveRange(1, 37), reason: rule.label);
        expect(rule.label, isNotEmpty);
      }
    });
  });

  group('Value-based fee calculation under amended Article 5', () {
    test('applies progressive bands and minimum fee', () {
      final result = calculateValueBasedFee(
        claimAmount: 15000000,
        domain: ClaimDomain.administrative,
      );
      // Civil and administrative claims apply all bands progressively.
      expect(result.feeYER, 125000);
    });

    test('applies minimum fee to small claims', () {
      final result = calculateValueBasedFee(
        claimAmount: 100000,
        domain: ClaimDomain.commercial,
      );
      expect(result.feeYER, 5000);
    });

    test('caps civil claims at 200,000 YER', () {
      final result = calculateValueBasedFee(
        claimAmount: 100000000,
        domain: ClaimDomain.civil,
      );
      expect(result.feeYER, 200000);
    });

    test('administrative claims apply all bands progressively without the civil cap', () {
      final result = calculateValueBasedFee(
        claimAmount: 100000000,
        domain: ClaimDomain.administrative,
      );
      expect(result.feeYER, 550000);
    });

    test('commercial claims apply the bracket percentage to the full claim value', () {
      final result = calculateValueBasedFee(
        claimAmount: 100000000,
        domain: ClaimDomain.commercial,
      );
      expect(result.feeYER, 500000);
    });

    test('converts foreign currency before applying the bands', () {
      final result = calculateValueBasedFee(
        claimAmount: 1000,
        domain: ClaimDomain.commercial,
        exchangeRateToYER: 1500,
      );
      expect(result.claimValueYER, 1500000);
      expect(result.feeYER, 15000);
    });

    test('calculates bankruptcy settlement distribution fee at one percent', () {
      expect(
        calculateBankruptcySettlementDistributionFee(
          distributableAssetsYER: 2500000,
        ),
        25000,
      );
    });

    test('calculates bankruptcy official trustee fee using Article 5 bands', () {
      expect(
        calculateBankruptcyOfficialTrusteeFee(netAssetsYER: 15000000),
        75000,
      );
    });

    test('rejects zero or negative amount and exchange rate', () {
      expect(
        () => calculateValueBasedFee(
          claimAmount: 0,
          domain: ClaimDomain.civil,
        ),
        throwsArgumentError,
      );
      expect(
        () => calculateValueBasedFee(
          claimAmount: 100,
          domain: ClaimDomain.civil,
          exchangeRateToYER: 0,
        ),
        throwsArgumentError,
      );
    });
  });
}
