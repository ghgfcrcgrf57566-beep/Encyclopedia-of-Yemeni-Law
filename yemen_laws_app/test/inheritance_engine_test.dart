import 'package:flutter_test/flutter_test.dart';
import 'package:yemen_law/screens/inheritance_calculator_screen.dart';

InheritanceInput input({
  double estate = 120,
  bool father = false,
  bool mother = false,
  bool grandfather = false,
  bool grandmother = false,
  int wives = 0,
  bool husband = false,
  int sons = 0,
  int daughters = 0,
  int sonsOfSon = 0,
  int daughtersOfSon = 0,
  int fullBrothers = 0,
  int fullSisters = 0,
  int paternalBrothers = 0,
  int paternalSisters = 0,
  int maternalSiblings = 0,
  int fullUncles = 0,
  int paternalUncles = 0,
  int fullMaleCousins = 0,
  int paternalMaleCousins = 0,
}) => InheritanceInput(
  estate: estate,
  deceasedMale: true,
  wives: wives,
  husband: husband,
  father: father,
  mother: mother,
  grandfather: grandfather,
  grandmother: grandmother,
  sons: sons,
  daughters: daughters,
  sonsOfSon: sonsOfSon,
  daughtersOfSon: daughtersOfSon,
  fullBrothers: fullBrothers,
  fullSisters: fullSisters,
  paternalBrothers: paternalBrothers,
  paternalSisters: paternalSisters,
  maternalSiblings: maternalSiblings,
  fullUncles: fullUncles,
  paternalUncles: paternalUncles,
  fullMaleCousins: fullMaleCousins,
  paternalMaleCousins: paternalMaleCousins,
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
        result.shares.any((share) => share.heir.startsWith('العم الشقيق') && share.amount == 0),
        isTrue,
      );
    });

    test('grandfather with siblings is not silently calculated as a simple case', () {
      final result = InheritanceEngine.calculate(
        input(grandfather: true, fullBrothers: 1),
      );

      expect(result.shares, isEmpty);
      expect(result.status, contains('خاصة'));
      expect(result.note, contains('المادة (320)'));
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
