import 'package:flutter_test/flutter_test.dart';
import 'package:yemen_law/screens/inheritance_calculator_screen.dart';

InheritanceInput input({
  double estate = 120,
  bool deceasedMale = true,
  bool father = false,
  bool mother = false,
  bool grandfather = false,
  bool maternalGrandmother = false,
  bool paternalGrandmother = false,
  int wives = 0,
  bool husband = false,
  int sons = 0,
  int daughters = 0,
  int sonsOfSon = 0,
  int daughtersOfSon = 0,
  int fullBrothers = 0,
  int fullBrotherSons = 0,
  int paternalBrotherSons = 0,
  int fullSisters = 0,
  int paternalBrothers = 0,
  int paternalSisters = 0,
  int maternalSiblings = 0,
  int fullUncles = 0,
  int paternalUncles = 0,
  int fullMaleCousins = 0,
  int paternalMaleCousins = 0,
  bool hasInheritanceImpediment = false,
  bool hasDhawuAlArham = false,
  bool hasOtherUnrepresentedHeirs = false,
  bool hasSpecialInheritanceCase = false,
}) => InheritanceInput(
  estate: estate,
  deceasedMale: deceasedMale,
  wives: wives,
  husband: husband,
  father: father,
  mother: mother,
  grandfather: grandfather,
  maternalGrandmother: maternalGrandmother,
  paternalGrandmother: paternalGrandmother,
  sons: sons,
  daughters: daughters,
  sonsOfSon: sonsOfSon,
  daughtersOfSon: daughtersOfSon,
  fullBrothers: fullBrothers,
  fullBrotherSons: fullBrotherSons,
  paternalBrotherSons: paternalBrotherSons,
  fullSisters: fullSisters,
  paternalBrothers: paternalBrothers,
  paternalSisters: paternalSisters,
  maternalSiblings: maternalSiblings,
  fullUncles: fullUncles,
  paternalUncles: paternalUncles,
  fullMaleCousins: fullMaleCousins,
  paternalMaleCousins: paternalMaleCousins,
  hasInheritanceImpediment: hasInheritanceImpediment,
  hasDhawuAlArham: hasDhawuAlArham,
  hasOtherUnrepresentedHeirs: hasOtherUnrepresentedHeirs,
  hasSpecialInheritanceCase: hasSpecialInheritanceCase,
);

double amountFor(InheritanceResult result, String startsWith) {
  return result.shares
      .where((share) => share.heir.startsWith(startsWith))
      .fold(0.0, (total, share) => total + share.amount);
}

void main() {
  group('InheritanceEngine - Yemen law regression cases', () {
    test('full sister becomes residuary with a daughter', () {
      final result = InheritanceEngine.calculate(
        input(daughters: 1, fullSisters: 1),
      );

      expect(amountFor(result, 'البنت'), closeTo(60, 0.001));
      expect(amountFor(result, 'الأخوات الشقيقات'), closeTo(60, 0.001));
    });

    test('full sister with a daughter takes priority over paternal brother', () {
      final result = InheritanceEngine.calculate(
        input(daughters: 1, fullSisters: 1, paternalBrothers: 1),
      );

      expect(amountFor(result, 'الأخوات الشقيقات'), closeTo(60, 0.001));
      expect(amountFor(result, 'الإخوة والأخوات لأب'), 0);
    });

    test('full uncle receives residue when no nearer residuary exists', () {
      final result = InheritanceEngine.calculate(input(fullUncles: 1));

      expect(amountFor(result, 'الأعمام الأشقاء'), closeTo(120, 0.001));
    });

    test('paternal uncle is excluded by full uncle', () {
      final result = InheritanceEngine.calculate(
        input(fullUncles: 1, paternalUncles: 1),
      );

      expect(amountFor(result, 'الأعمام الأشقاء'), closeTo(120, 0.001));
      expect(amountFor(result, 'الأعمام لأب'), 0);
    });

    test('paternal uncle receives residue when no full uncle or nearer agnate exists', () {
      final result = InheritanceEngine.calculate(input(paternalUncles: 1));

      expect(amountFor(result, 'الأعمام لأب'), closeTo(120, 0.001));
    });

    test('son of full brother takes residue before uncles and paternal brother sons', () {
      final result = InheritanceEngine.calculate(
        input(fullBrotherSons: 1, paternalBrotherSons: 1, fullUncles: 1),
      );

      expect(amountFor(result, 'أبناء الإخوة الأشقاء'), closeTo(120, 0.001));
      expect(
        result.shares.any((share) => share.heir.startsWith('أبناء الإخوة لأب') && share.amount == 0),
        isTrue,
      );
      expect(
        result.shares.any((share) => share.heir.startsWith('الأعمام الأشقاء') && share.amount == 0),
        isTrue,
      );
    });

    test('son of paternal brother takes residue before uncles when no full brother son exists', () {
      final result = InheritanceEngine.calculate(
        input(paternalBrotherSons: 1, fullUncles: 1),
      );

      expect(amountFor(result, 'أبناء الإخوة لأب'), closeTo(120, 0.001));
      expect(
        result.shares.any((share) => share.heir.startsWith('الأعمام الأشقاء') && share.amount == 0),
        isTrue,
      );
    });

    test('full paternal-line cousin receives residue after uncles are absent', () {
      final result = InheritanceEngine.calculate(input(fullMaleCousins: 1));

      expect(amountFor(result, 'أبناء الأعمام الأشقاء'), closeTo(120, 0.001));
    });

    test('paternal cousin receives residue only after full cousin is absent', () {
      final result = InheritanceEngine.calculate(
        input(fullMaleCousins: 1, paternalMaleCousins: 1),
      );

      expect(amountFor(result, 'أبناء الأعمام الأشقاء'), closeTo(120, 0.001));
      expect(amountFor(result, 'أبناء الأعمام لأب'), 0);
    });

    test('son excludes uncle from residue', () {
      final result = InheritanceEngine.calculate(input(sons: 1, fullUncles: 1));

      expect(amountFor(result, 'الأبناء والبنات'), closeTo(120, 0.001));
      expect(
        result.shares.any((share) => share.heir.startsWith('الأعمام الأشقاء') && share.amount == 0),
        isTrue,
      );
    });

    test('grandfather shares as a brother with one full brother under article 320', () {
      final result = InheritanceEngine.calculate(
        input(grandfather: true, fullBrothers: 1),
      );

      expect(amountFor(result, 'الجد الصحيح'), closeTo(60, 0.001));
      expect(amountFor(result, 'الإخوة والأخوات الأشقاء'), closeTo(60, 0.001));
    });

    test('male descendant receives residue while grandfather takes one sixth', () {
      final result = InheritanceEngine.calculate(
        input(grandfather: true, sons: 1, fullBrothers: 1),
      );

      expect(amountFor(result, 'الجد الصحيح'), closeTo(20, 0.001));
      expect(amountFor(result, 'الأبناء والبنات'), closeTo(100, 0.001));
      expect(amountFor(result, 'الإخوة والأخوات الأشقاء'), 0);
    });

    test('grandfather receives residue after sisters fixed shares when no descendants exist', () {
      final result = InheritanceEngine.calculate(
        input(grandfather: true, fullSisters: 1),
      );

      expect(amountFor(result, 'الأخت الشقيقة'), closeTo(60, 0.001));
      expect(amountFor(result, 'الجد الصحيح'), closeTo(60, 0.001));
    });

    test('grandfather and full sister share residue as brother and sister with one daughter', () {
      final result = InheritanceEngine.calculate(
        input(grandfather: true, daughters: 1, fullSisters: 1),
      );

      expect(amountFor(result, 'البنت'), closeTo(60, 0.001));
      expect(amountFor(result, 'الجد الصحيح'), closeTo(40, 0.001));
      expect(amountFor(result, 'الإخوة والأخوات الأشقاء'), closeTo(20, 0.001));
    });

    test('grandfather is guaranteed one sixth when sharing with many brothers would reduce it', () {
      final result = InheritanceEngine.calculate(
        input(grandfather: true, fullBrothers: 11),
      );

      expect(amountFor(result, 'الجد الصحيح'), closeTo(20, 0.001));
      expect(amountFor(result, 'الإخوة والأخوات الأشقاء'), closeTo(100, 0.001));
    });

    test('grandfather takes residue after the fixed shares of sisters not made residuary', () {
      final result = InheritanceEngine.calculate(
        input(grandfather: true, fullSisters: 11),
      );

      expect(amountFor(result, 'الأخوات الشقيقات'), closeTo(80, 0.001));
      expect(amountFor(result, 'الجد الصحيح'), closeTo(40, 0.001));
    });

    test('maternal grandmother inherits when mother is absent even if father is present', () {
      final result = InheritanceEngine.calculate(
        input(father: true, maternalGrandmother: true),
      );

      expect(amountFor(result, 'الجدات'), closeTo(20, 0.001));
      expect(amountFor(result, 'الأب'), closeTo(100, 0.001));
    });

    test('paternal grandmother is blocked by father', () {
      final result = InheritanceEngine.calculate(
        input(father: true, paternalGrandmother: true),
      );

      expect(amountFor(result, 'الجدات'), 0);
      expect(
        result.shares.any((share) => share.heir.startsWith('أم الأب') && share.amount == 0),
        isTrue,
      );
    });

    test('two eligible grandmothers share one sixth equally', () {
      final result = InheritanceEngine.calculate(
        input(sons: 1, maternalGrandmother: true, paternalGrandmother: true),
      );

      expect(amountFor(result, 'الجدات'), closeTo(20, 0.001));
      final details = result.shares.firstWhere((share) => share.heir.startsWith('الجدات')).details;
      expect(details, hasLength(2));
      expect(details[0], contains('10.00'));
      expect(details[1], contains('10.00'));
      expect(amountFor(result, 'الأبناء والبنات'), closeTo(100, 0.001));
    });

    test('mother blocks both grandmothers', () {
      final result = InheritanceEngine.calculate(
        input(mother: true, maternalGrandmother: true, paternalGrandmother: true),
      );

      expect(amountFor(result, 'الجدات'), 0);
      expect(
        result.shares.any((share) => share.heir.startsWith('الجدات') && share.amount == 0),
        isTrue,
      );
    });

    test('awl updates displayed fractions to the final shares', () {
      final result = InheritanceEngine.calculate(
        input(
          deceasedMale: false,
          husband: true,
          mother: true,
          fullSisters: 2,
        ),
      );

      final husband = result.shares.firstWhere((share) => share.heir == 'الزوج');
      final mother = result.shares.firstWhere((share) => share.heir == 'الأم');
      final sisters = result.shares.firstWhere((share) => share.heir.startsWith('الأخوات الشقيقات'));
      expect(husband.fraction, '3/8');
      expect(mother.fraction, '1/8');
      expect(sisters.fraction, '1/2');
    });

    test('Yemeni mushtaraka case is not silently misdistributed', () {
      final result = InheritanceEngine.calculate(
        input(
          deceasedMale: false,
          husband: true,
          mother: true,
          maternalSiblings: 2,
          fullBrothers: 1,
        ),
      );

      expect(result.shares, isEmpty);
      expect(result.status, contains('استكمال البيانات'));
      expect(result.note, contains('المادة (313)'));
    });

    test('calculation stops when an inheritance impediment is reported', () {
      final result = InheritanceEngine.calculate(
        input(sons: 1, hasInheritanceImpediment: true),
      );

      expect(result.shares, isEmpty);
      expect(result.note, contains('المواد (304–306)'));
    });

    test('calculation stops when distant kindred are reported', () {
      final result = InheritanceEngine.calculate(
        input(daughters: 1, hasDhawuAlArham: true),
      );

      expect(result.shares, isEmpty);
      expect(result.note, contains('المواد (326)'));
    });

    test('calculation stops for pregnancy, missing heir, khuntha, or multiple-death cases', () {
      final result = InheritanceEngine.calculate(
        input(sons: 1, hasSpecialInheritanceCase: true),
      );

      expect(result.shares, isEmpty);
      expect(result.note, contains('المواد (306) و(329–332)'));
    });

    test('calculation stops when an unrepresented heir is reported', () {
      final result = InheritanceEngine.calculate(
        input(sons: 1, hasOtherUnrepresentedHeirs: true),
      );

      expect(result.shares, isEmpty);
      expect(result.note, contains('وارث غير ممثل'));
    });

    test('calculation is refused when no heirs are entered', () {
      final result = InheritanceEngine.calculate(input());

      expect(result.shares, isEmpty);
      expect(result.note, contains('لم يتم إدخال أي وارث'));
    });

    test('two maternal siblings reduce the mothers share even when blocked by the father', () {
      final result = InheritanceEngine.calculate(
        input(father: true, mother: true, maternalSiblings: 2),
      );

      expect(amountFor(result, 'الأم'), closeTo(20, 0.001));
      expect(amountFor(result, 'الأب'), closeTo(100, 0.001));
      expect(
        result.shares.any((share) =>
            share.heir.startsWith('الإخوة والأخوات لأم') &&
            share.amount == 0),
        isTrue,
      );
    });

    test('paternal sister completes two thirds with one full sister', () {
      final result = InheritanceEngine.calculate(
        input(fullSisters: 1, paternalSisters: 1),
      );

      final full = amountFor(result, 'الأخت الشقيقة');
      final paternal = amountFor(result, 'الأخوات لأب');
      expect(full / paternal, closeTo(3, 0.001));
    });

    test('father receives fixed sixth and residue with one daughter', () {
      final result = InheritanceEngine.calculate(
        input(father: true, daughters: 1),
      );

      expect(amountFor(result, 'البنت'), closeTo(60, 0.001));
      expect(amountFor(result, 'الأب'), closeTo(60, 0.001));
    });
  });
}
