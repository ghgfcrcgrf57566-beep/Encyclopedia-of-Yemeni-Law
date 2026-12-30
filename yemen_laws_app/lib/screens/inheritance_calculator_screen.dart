import 'package:flutter/material.dart';

class InheritanceCalculatorScreen extends StatefulWidget {
  const InheritanceCalculatorScreen({super.key});

  @override
  State<InheritanceCalculatorScreen> createState() => _InheritanceCalculatorScreenState();
}

class _InheritanceCalculatorScreenState extends State<InheritanceCalculatorScreen> {
  final _amountController = TextEditingController();
  String _deceasedGender = 'male';
  int _wives = 0;
  int _husband = 0;
  int _father = 0;
  int _mother = 0;
  int _grandfather = 0;
  int _maternalGrandmother = 0;
  int _paternalGrandmother = 0;
  int _sons = 0;
  int _daughters = 0;
  int _sonsOfSon = 0;
  int _daughtersOfSon = 0;
  int _fullBrothers = 0;
  int _fullBrotherSons = 0;
  int _paternalBrotherSons = 0;
  int _fullSisters = 0;
  int _paternalBrothers = 0;
  int _paternalSisters = 0;
  int _maternalSiblings = 0;
  int _fullUncles = 0;
  int _paternalUncles = 0;
  int _fullMaleCousins = 0;
  int _paternalMaleCousins = 0;
  bool _hasInheritanceImpediment = false;
  bool _hasDhawuAlArham = false;
  bool _hasOtherUnrepresentedHeirs = false;
  bool _hasSpecialInheritanceCase = false;
  bool _showResult = false;
  InheritanceResult? _result;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _calculate() {
    final estate = double.tryParse(_amountController.text.trim().replaceAll(',', ''));
    if (estate == null || estate <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أدخل قيمة صحيحة للتركة.')));
      return;
    }
    final input = InheritanceInput(
      estate: estate,
      deceasedMale: _deceasedGender == 'male',
      wives: _deceasedGender == 'male' ? _wives : 0,
      husband: _deceasedGender == 'female' && _husband > 0,
      father: _father > 0,
      mother: _mother > 0,
      grandfather: _grandfather > 0,
      maternalGrandmother: _maternalGrandmother > 0,
      paternalGrandmother: _paternalGrandmother > 0,
      sons: _sons,
      daughters: _daughters,
      sonsOfSon: _sonsOfSon,
      daughtersOfSon: _daughtersOfSon,
      fullBrothers: _fullBrothers,
      fullBrotherSons: _fullBrotherSons,
      paternalBrotherSons: _paternalBrotherSons,
      fullSisters: _fullSisters,
      paternalBrothers: _paternalBrothers,
      paternalSisters: _paternalSisters,
      maternalSiblings: _maternalSiblings,
      fullUncles: _fullUncles,
      paternalUncles: _paternalUncles,
      fullMaleCousins: _fullMaleCousins,
      paternalMaleCousins: _paternalMaleCousins,
      hasInheritanceImpediment: _hasInheritanceImpediment,
      hasDhawuAlArham: _hasDhawuAlArham,
      hasOtherUnrepresentedHeirs: _hasOtherUnrepresentedHeirs,
      hasSpecialInheritanceCase: _hasSpecialInheritanceCase,
    );
    setState(() {
      _result = InheritanceEngine.calculate(input);
      _showResult = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A2A2A),
        centerTitle: true,
        title: const Text('حاسبة المواريث والتركات', style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _accordion('بيانات التركة والمتوفى', Icons.account_balance_wallet_rounded, [
            TextField(controller: _amountController, keyboardType: const TextInputType.numberWithOptions(decimal: true), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold), decoration: _inputDecoration('قيمة التركة بعد التجهيز والدين والوصية', Icons.account_balance_wallet_outlined)),
            const SizedBox(height: 14),
            Row(children: [Expanded(child: _gender('ذكر', 'male', Icons.male)), const SizedBox(width: 10), Expanded(child: _gender('أنثى', 'female', Icons.female))]),
          ]),
          _accordion('الأصول والزوج / الزوجات', Icons.family_restroom_rounded, [
            if (_deceasedGender == 'male') _counter('عدد الزوجات', _wives, (v) => setState(() => _wives = v.clamp(0, 4).toInt()))
            else _counter('الزوج', _husband, (v) => setState(() => _husband = v.clamp(0, 1).toInt())),
            _counter('الأب', _father, (v) => setState(() => _father = v.clamp(0, 1).toInt())),
            _counter('الأم', _mother, (v) => setState(() => _mother = v.clamp(0, 1).toInt())),
            _counter('الجد الصحيح', _grandfather, (v) => setState(() => _grandfather = v.clamp(0, 1).toInt())),
            _counter('أم الأم (الجدة من جهة الأم)', _maternalGrandmother, (v) => setState(() => _maternalGrandmother = v.clamp(0, 1).toInt())),
            _counter('أم الأب (الجدة من جهة الأب)', _paternalGrandmother, (v) => setState(() => _paternalGrandmother = v.clamp(0, 1).toInt())),
          ]),
          _accordion('التحقق من الحالات الخاصة', Icons.fact_check_rounded, [
            _switch('يوجد مانع إرث لدى أحد الورثة (كالقتل أو اختلاف الدين)', _hasInheritanceImpediment, (v) => setState(() => _hasInheritanceImpediment = v)),
            _switch('يوجد ذوو أرحام غير مدخلين (كالأخوال والخالات وأولاد الأخوات)', _hasDhawuAlArham, (v) => setState(() => _hasDhawuAlArham = v)),
            _switch('يوجد وارث آخر غير موجود في الخانات', _hasOtherUnrepresentedHeirs, (v) => setState(() => _hasOtherUnrepresentedHeirs = v)),
            _switch('توجد حالة خاصة: حمل أو مفقود أو خنثى مشكل أو وفاة متزامنة أو تعدد جهة الإرث', _hasSpecialInheritanceCase, (v) => setState(() => _hasSpecialInheritanceCase = v)),
          ]),
          _accordion('الفروع والإخوة', Icons.groups_rounded, [
            _counter('الأبناء الذكور', _sons, (v) => setState(() => _sons = v.clamp(0, 50).toInt())),
            _counter('البنات', _daughters, (v) => setState(() => _daughters = v.clamp(0, 50).toInt())),
            _counter('أبناء الابن', _sonsOfSon, (v) => setState(() => _sonsOfSon = v.clamp(0, 50).toInt())),
            _counter('بنات الابن', _daughtersOfSon, (v) => setState(() => _daughtersOfSon = v.clamp(0, 50).toInt())),
            _counter('الإخوة الأشقاء', _fullBrothers, (v) => setState(() => _fullBrothers = v.clamp(0, 50).toInt())),
            _counter('أبناء الإخوة الأشقاء', _fullBrotherSons, (v) => setState(() => _fullBrotherSons = v.clamp(0, 50).toInt())),
            _counter('أبناء الإخوة لأب', _paternalBrotherSons, (v) => setState(() => _paternalBrotherSons = v.clamp(0, 50).toInt())),
            _counter('الأخوات الشقيقات', _fullSisters, (v) => setState(() => _fullSisters = v.clamp(0, 50).toInt())),
            _counter('الإخوة لأب', _paternalBrothers, (v) => setState(() => _paternalBrothers = v.clamp(0, 50).toInt())),
            _counter('الأخوات لأب', _paternalSisters, (v) => setState(() => _paternalSisters = v.clamp(0, 50).toInt())),
            _counter('الإخوة والأخوات لأم', _maternalSiblings, (v) => setState(() => _maternalSiblings = v.clamp(0, 50).toInt())),
          ]),
          _accordion('الأعمام والعصبات', Icons.account_tree_rounded, [
            _counter('العم الشقيق', _fullUncles, (v) => setState(() => _fullUncles = v.clamp(0, 50).toInt())),
            _counter('العم لأب', _paternalUncles, (v) => setState(() => _paternalUncles = v.clamp(0, 50).toInt())),
            _counter('ابن العم الشقيق', _fullMaleCousins, (v) => setState(() => _fullMaleCousins = v.clamp(0, 50).toInt())),
            _counter('ابن العم لأب', _paternalMaleCousins, (v) => setState(() => _paternalMaleCousins = v.clamp(0, 50).toInt())),
          ]),
          const SizedBox(height: 8),
          SizedBox(height: 52, child: ElevatedButton.icon(onPressed: _calculate, icon: const Icon(Icons.calculate_rounded, color: Colors.black), label: const Text('احسب الأنصبة الشرعية', style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))))),
          const SizedBox(height: 20),
          if (_showResult && _result != null) _resultCard(_result!),
        ]),
      ),
      ),
    );
  }

  Widget _accordion(String title, IconData icon, List<Widget> children) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(color: const Color(0xFF252525), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
    child: Theme(data: Theme.of(context).copyWith(dividerColor: Colors.transparent), child: ExpansionTile(initiallyExpanded: false, tilePadding: const EdgeInsets.symmetric(horizontal: 14), childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12), leading: Icon(icon, color: const Color(0xFFD4AF37)), title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), children: children)),
  );

  InputDecoration _inputDecoration(String hint, IconData icon) => InputDecoration(
    hintText: hint, hintStyle: const TextStyle(color: Colors.white38, fontSize: 13), filled: true, fillColor: const Color(0xFF2A2A2A),
    prefixIcon: Icon(icon, color: const Color(0xFFD4AF37)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white10)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFD4AF37))),
  );

  Widget _header(String text) => Padding(padding: const EdgeInsets.only(bottom: 7), child: Text(text, style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 15, fontWeight: FontWeight.bold)));

  Widget _gender(String label, String value, IconData icon) {
    final selected = _deceasedGender == value;
    return InkWell(onTap: () => setState(() => _deceasedGender = value), child: Container(
      padding: const EdgeInsets.symmetric(vertical: 13), decoration: BoxDecoration(color: selected ? const Color(0xFFD4AF37).withOpacity(.18) : const Color(0xFF2A2A2A), borderRadius: BorderRadius.circular(10), border: Border.all(color: selected ? const Color(0xFFD4AF37) : Colors.white10)),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, color: selected ? const Color(0xFFD4AF37) : Colors.white54), const SizedBox(width: 7), Text(label, style: TextStyle(color: selected ? Colors.white : Colors.white54, fontWeight: FontWeight.bold))]),
    ));
  }

  Widget _counter(String label, int count, ValueChanged<int> onChanged) => Container(
    margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: const Color(0xFF2A2A2A), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white10)),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)), Row(children: [IconButton(onPressed: count > 0 ? () => onChanged(count - 1) : null, icon: const Icon(Icons.remove_circle_outline, color: Color(0xFFD4AF37))), Text('$count', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), IconButton(onPressed: () => onChanged(count + 1), icon: const Icon(Icons.add_circle_outline, color: Color(0xFFD4AF37)))])]),
  );


  Widget _buildShareRow(HeirShare s) {
    final header = Row(children: [
      Expanded(child: Text(s.heir, style: TextStyle(color: s.amount == 0 ? Colors.white54 : Colors.white, fontWeight: FontWeight.w600))),
      Text(s.fraction, style: TextStyle(color: s.amount == 0 ? Colors.redAccent : const Color(0xFFD4AF37), fontSize: 12, fontWeight: FontWeight.bold)),
      const SizedBox(width: 10),
      Text(s.amount == 0 ? 'محجوب' : '${s.amount.toStringAsFixed(2)} ريال', style: TextStyle(color: s.amount == 0 ? Colors.redAccent : Colors.white, fontWeight: FontWeight.bold)),
    ]);
    if (s.details.isEmpty) {
      return Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: header);
    }
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(10)),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 8),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          title: header,
          trailing: const Icon(Icons.expand_more, color: Color(0xFFD4AF37)),
          children: s.details.map((detail) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              const Icon(Icons.person_outline, size: 16, color: Color(0xFFD4AF37)),
              const SizedBox(width: 7),
              Expanded(child: Text(detail, style: const TextStyle(color: Colors.white70, fontSize: 13))),
            ]),
          )).toList(),
        ),
      ),
    );
  }

  Widget _switch(String label, bool value, ValueChanged<bool> onChanged) => Container(
    margin: const EdgeInsets.only(bottom: 6), decoration: BoxDecoration(color: const Color(0xFF2A2A2A), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white10)),
    child: SwitchListTile(value: value, onChanged: onChanged, activeColor: const Color(0xFFD4AF37), title: Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)), contentPadding: const EdgeInsets.symmetric(horizontal: 8),
    ));

  Widget _resultCard(InheritanceResult result) => Container(
    padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: const Color(0xFF2A2A2A), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFD4AF37), width: 1.3)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: const [Icon(Icons.account_balance_rounded, color: Color(0xFFD4AF37)), SizedBox(width: 8), Expanded(child: Text('نتيجة قسمة التركة', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)))]),
      const Divider(color: Colors.white24, height: 22),
      if (result.steps.isNotEmpty) ...[
        Text(result.status, style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
      ],
      ...result.shares.map(_buildShareRow),
      const SizedBox(height: 8),
      Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(8)), child: Text(result.note, style: const TextStyle(color: Colors.white60, fontSize: 11, height: 1.5))),
    ]),
  );
}

class InheritanceInput {
  final double estate;
  final bool deceasedMale, husband, father, mother, grandfather, maternalGrandmother, paternalGrandmother, hasInheritanceImpediment, hasDhawuAlArham, hasOtherUnrepresentedHeirs, hasSpecialInheritanceCase;
  final int wives, sons, daughters, sonsOfSon, daughtersOfSon, fullBrothers, fullBrotherSons, paternalBrotherSons, fullSisters, paternalBrothers, paternalSisters, maternalSiblings, fullUncles, paternalUncles, fullMaleCousins, paternalMaleCousins;
  const InheritanceInput({required this.estate, required this.deceasedMale, required this.wives, required this.husband, required this.father, required this.mother, required this.grandfather, required this.maternalGrandmother, required this.paternalGrandmother, required this.sons, required this.daughters, required this.sonsOfSon, required this.daughtersOfSon, required this.fullBrothers, required this.fullBrotherSons, required this.paternalBrotherSons, required this.fullSisters, required this.paternalBrothers, required this.paternalSisters, required this.maternalSiblings, required this.fullUncles, required this.paternalUncles, required this.fullMaleCousins, required this.paternalMaleCousins, required this.hasInheritanceImpediment, required this.hasDhawuAlArham, required this.hasOtherUnrepresentedHeirs, required this.hasSpecialInheritanceCase});
}

class HeirShare {
  final String heir, fraction;
  final double amount;
  final List<String> details;
  const HeirShare(this.heir, this.fraction, this.amount, {this.details = const []});
}

class InheritanceResult {
  final List<HeirShare> shares;
  final String status, note;
  final List<String> steps;
  const InheritanceResult({required this.shares, required this.status, required this.note, required this.steps});
}

class _Bucket {
  double share = 0;
  String fraction = '';
  String reason = '';
  _Bucket(this.share, this.fraction, this.reason);
}

class InheritanceEngine {
  static InheritanceResult calculate(InheritanceInput i) {
    final shares = <String, _Bucket>{};
    final notes = <String>[];
    final hasDesc = i.sons + i.daughters + i.sonsOfSon + i.daughtersOfSon > 0;
    final hasMaleDesc = i.sons + i.sonsOfSon > 0;
    final siblingCount = i.fullBrothers + i.fullSisters + i.paternalBrothers + i.paternalSisters + i.maternalSiblings;
    final hasFullSiblings = i.fullBrothers + i.fullSisters > 0;
    final hasPaternalSiblings = i.paternalBrothers + i.paternalSisters > 0;
    final grandfatherSharesWithSiblings = i.grandfather && !i.father && !hasMaleDesc &&
        (i.fullBrothers + i.paternalBrothers > 0 ||
         ((i.daughters > 0 || i.daughtersOfSon > 0) && i.fullSisters + i.paternalSisters > 0));
    final hasAnyHeir = i.wives > 0 || i.husband || i.father || i.mother ||
        i.grandfather || i.maternalGrandmother || i.paternalGrandmother || hasDesc || siblingCount > 0 ||
        i.fullBrotherSons > 0 || i.paternalBrotherSons > 0 ||
        i.fullUncles > 0 || i.paternalUncles > 0 ||
        i.fullMaleCousins > 0 || i.paternalMaleCousins > 0;

    InheritanceResult unsupported(String message) => InheritanceResult(
      shares: const [],
      status: 'تحتاج المسألة إلى استكمال البيانات',
      note: message,
      steps: const ['لم تُعرض قسمة نهائية لعدم كفاية بيانات الورثة أو لوجود صورة تحتاج معالجة مستقلة.'],
    );

    if (i.hasInheritanceImpediment) {
      return unsupported('أُشير إلى وجود مانع إرث لدى أحد الورثة. لا تكفي الحاسبة الحالية لتحديد أثر المانع على شخص بعينه؛ يجب تحديد الوارث والمانع وتطبيق أحكام المواد (304–306) قبل القسمة.');
    }
    if (i.hasDhawuAlArham) {
      return unsupported('أُشير إلى وجود ذوي أرحام، والحاسبة لم تستكمل بعد إدخال أصنافهم وترتيبهم وفق المواد (326) وما بعدها. أُوقف الرد الآلي حتى لا يُحجب حق وارث غير مدخل.');
    }
    if (i.hasSpecialInheritanceCase) {
      return unsupported('توجد حالة خاصة تتعلق بالحمل أو المفقود أو الخنثى المشكل أو الوفاة المتزامنة أو تعدد جهة الإرث. يلزم تطبيق المواد (306) و(329–332) بحسب الواقعة قبل توزيع التركة.');
    }
    if (i.hasOtherUnrepresentedHeirs) {
      return unsupported('أُشير إلى وجود وارث غير ممثل في خانات الحاسبة. يجب إدخال جميع الورثة وتحديد درجاتهم قبل حساب الأنصبة.');
    }
    if (!hasAnyHeir) {
      return unsupported('لم يتم إدخال أي وارث. أدخل جميع الورثة الموجودين قبل حساب التركة.');
    }
    if ((i.deceasedMale && i.husband) || (!i.deceasedMale && i.wives > 0)) {
      return unsupported('بيانات الزوج أو الزوجات لا تتفق مع جنس المتوفى. صحح بيانات المتوفى والزوج قبل الحساب.');
    }

     if (i.grandfather && hasFullSiblings && hasPaternalSiblings) {
      return unsupported('اجتمع الجد الصحيح مع إخوة أشقاء وإخوة لأب. يلزم تحديد مراتب الحجب والقوة بين الصنفين قبل تطبيق المادة (320)، ولذلك أُوقف الحساب منعاً لنتيجة غير موثوقة.');
    }

    void add(String key, double value, String fraction, String reason) {
      if (value > 0) shares[key] = _Bucket(value, fraction, reason);
    }

    // موانع وحجب الفروع المتقدمة وفق مواد 323 و324 من قانون الأحوال الشخصية اليمني.
    if (i.deceasedMale) {
      if (i.wives > 0) add('الزوجات (${i.wives})', hasDesc ? 1 / 8 : 1 / 4, hasDesc ? '1/8' : '1/4', 'فرض الزوجات');
    } else if (i.husband) {
      add('الزوج', hasDesc ? 1 / 4 : 1 / 2, hasDesc ? '1/4' : '1/2', 'فرض الزوج');
    }

    if (i.mother) {
      final special = !hasDesc && siblingCount == 0 && (i.father || i.grandfather) && (i.husband || i.wives > 0);
      final value = special ? 1 / 3 : ((hasDesc || siblingCount >= 2) ? 1 / 6 : 1 / 3);
      add('الأم', value, special ? '1/3 من الباقي' : (value == 1 / 6 ? '1/6' : '1/3'), 'فرض الأم');
    }

    if (i.father) {
      if (hasDesc) add('الأب', 1 / 6, '1/6', 'فرض الأب مع الفرع الوارث');
      // مع بنت/بنات فقط يأخذ الأب السدس والباقي تعصيباً، يعالج الباقي أدناه.
    } else if (i.grandfather && !i.father) {
      if (hasDesc && !grandfatherSharesWithSiblings) {
        add('الجد الصحيح', 1 / 6, '1/6', 'فرض الجد مع الفرع الوارث وفق المادة (321).');
      }
    }

    final eligibleGrandmothers = <String>[];
    if (i.maternalGrandmother && !i.mother) eligibleGrandmothers.add('أم الأم');
    if (i.paternalGrandmother && !i.mother && !i.father) eligibleGrandmothers.add('أم الأب');
    if (eligibleGrandmothers.isNotEmpty) {
      add('الجدات (${eligibleGrandmothers.length})', 1 / 6, '1/6', 'فرض الجدة أو الجدات المستحقات مجتمعـات.');
      notes.add('احتُسبت الجدات من جهة الأم والأب بحسب المدخلات؛ لا تشمل هذه الشاشة الجدات الأعلى من الدرجة الأولى.');
    }
    if (i.mother && (i.maternalGrandmother || i.paternalGrandmother)) notes.add('الجدات محجوبات بوجود الأم.');
    if (i.father && i.paternalGrandmother && !i.mother) notes.add('أم الأب محجوبة بوجود الأب، ولا يؤثر ذلك في استحقاق أم الأم إن أُدخلت.');

    // الإخوة لأم: يحجبون بالفرع الوارث وبالأب/الجد.
    if (i.maternalSiblings > 0 && !hasDesc && !i.father && !i.grandfather) {
      add('الإخوة والأخوات لأم (${i.maternalSiblings})', i.maternalSiblings == 1 ? 1 / 6 : 1 / 3, i.maternalSiblings == 1 ? '1/6' : '1/3', 'فرض الإخوة لأم');
    } else if (i.maternalSiblings > 0) {
      notes.add('الإخوة والأخوات لأم محجوبون بالفرع الوارث أو الأصل الذكر.');
    }

    // البنات مع الأبناء: عصبة للذكر مثل حظ الأنثيين.
    if (i.sons > 0) {
      add('الأبناء والبنات (${i.sons + i.daughters})', 0, 'عصبة', 'للذكر مثل حظ الأنثيين');
    } else if (i.daughters == 1) {
      add('البنت', 1 / 2, '1/2', 'فرض البنت');
    } else if (i.daughters > 1) {
      add('البنات (${i.daughters})', 2 / 3, '2/3', 'فرض البنات');
    }

    // بنت الابن: تسقط بالابن، وتكمل الثلثين مع بنت واحدة عند عدم وجود معصب.
    if (i.sons == 0 && i.daughtersOfSon > 0) {
      if (i.daughters >= 2 && i.sonsOfSon == 0) {
        notes.add('بنات الابن محجوبات بالبنتين فأكثر لعدم وجود معصب.');
      } else if (i.sonsOfSon > 0) {
        // يعاملن مع أبناء الابن كعصبة، ويضاف الباقي لاحقاً.
      } else if (i.daughters == 1) {
        add('بنات الابن (${i.daughtersOfSon})', 1 / 6, '1/6', 'تكملة الثلثين مع بنت واحدة');
      } else {
        add('بنات الابن (${i.daughtersOfSon})', 2 / 3, '2/3', 'فرض بنات الابن');
      }
    }

    // أحكام الإخوة مع الجد لا تسقطهم آلياً: المادة (320) تجعل الجد كأخ،
    // وتضمن له السدس على الأقل؛ أما الأخوات غير المعصبات فيأخذن فروضهن والجد الباقي.
    final fullBlocked = hasMaleDesc || i.father ||
        (i.grandfather && (i.fullBrothers > 0 || grandfatherSharesWithSiblings));
    if (i.fullBrothers > 0 && !fullBlocked) {
      // يأخذون الباقي كعصبة بعد الفروض.
    } else if (i.fullSisters > 0 && !fullBlocked && i.daughters == 0 && i.daughtersOfSon == 0) {
      if (i.fullSisters == 1) add('الأخت الشقيقة', 1 / 2, '1/2', 'فرض الأخت الشقيقة');
      else add('الأخوات الشقيقات (${i.fullSisters})', 2 / 3, '2/3', 'فرض الأخوات الشقيقات');
    }

    final paternalBlocked = hasMaleDesc || i.father ||
        (i.grandfather && (i.paternalBrothers > 0 || grandfatherSharesWithSiblings)) ||
        i.fullBrothers > 0 || i.fullSisters >= 2;
    if (i.paternalSisters > 0 && !paternalBlocked && i.paternalBrothers == 0 && i.daughters == 0 && i.daughtersOfSon == 0) {
      if (i.fullSisters == 1) {
        add('الأخوات لأب (${i.paternalSisters})', 1 / 6, '1/6', 'تكملة الثلثين مع الأخت الشقيقة الواحدة');
      } else if (i.paternalSisters == 1) {
        add('الأخت لأب', 1 / 2, '1/2', 'فرض الأخت لأب');
      } else {
        add('الأخوات لأب (${i.paternalSisters})', 2 / 3, '2/3', 'فرض الأخوات لأب');
      }
    }

    // الأم الخاصة في مسألتي زوج/أبوين أو زوجة/أبوين: ثلث الباقي لا ثلث جميع التركة.
    if (i.mother && !hasDesc && siblingCount == 0 && (i.father || i.grandfather) && (i.husband || i.wives > 0)) {
      final spouse = shares.values.where((b) => b.reason == 'فرض الزوج' || b.reason == 'فرض الزوجات').fold(0.0, (a, b) => a + b.share);
      shares['الأم'] = _Bucket((1 - spouse) / 3, '1/3 من الباقي', 'ثلث الباقي في مسألة الأبوين');
    }

    // إذا كان الجد مع أخوات غير معصبات، يأخذ الباقي؛ فإن كان أقل من السدس
    // استحق السدس فرضاً وفق المادة (320/ب)، وتطبق قاعدة العول عند تجاوز مجموع الفروض.
    final grandfatherWithUnasabbatedSisters = i.grandfather && !i.father &&
        i.fullBrothers == 0 && i.paternalBrothers == 0 &&
        (i.fullSisters + i.paternalSisters > 0) &&
        i.daughters == 0 && i.daughtersOfSon == 0;
    var fixed = shares.values.fold(0.0, (a, b) => a + b.share);
    // المسألة المشتركة: إذا استغرقت الفروض التركة مع الإخوة لأم وأخ شقيق،
    // نصت المادة (313) على مشاركة الأخ الشقيق لهم في الثلث.
    if (i.maternalSiblings > 0 && i.fullBrothers > 0 &&
        !hasDesc && !i.father && i.mother && (i.husband || i.wives > 0) &&
        fixed >= 0.999999) {
      return unsupported('هذه صورة المسألة المشتركة المنصوص عليها في المادة (313)؛ يشترك الأخ الشقيق مع الإخوة لأم في الثلث عند استغراق الفروض التركة. لم تُنفذ المشاركة آلياً بعد، لذلك أُوقف الحساب حتى لا تُعرض قسمة خاطئة.');
    }
    if (grandfatherWithUnasabbatedSisters && (1 - fixed) < (1 / 6)) {
      add('الجد الصحيح', 1 / 6, '1/6', 'فرض الجد عند نقص الباقي عن السدس وفق المادة (320/ب).');
      fixed = shares.values.fold(0.0, (a, b) => a + b.share);
    }
    final grandfatherSharesAsResiduary = i.grandfather && !i.father && !hasMaleDesc &&
        (i.fullBrothers + i.paternalBrothers > 0 ||
         ((i.daughters > 0 || i.daughtersOfSon > 0) &&
          i.fullSisters + i.paternalSisters > 0));
    if (grandfatherSharesAsResiduary && !shares.containsKey('الجد الصحيح')) {
      final siblingsWeight = i.fullBrothers * 2 + i.fullSisters +
          i.paternalBrothers * 2 + i.paternalSisters;
      final grandfatherWeight = 2;
      final totalWeight = siblingsWeight + grandfatherWeight;
      final shareByMuqasama = (1 - fixed) * grandfatherWeight / totalWeight;
      if (shareByMuqasama < (1 / 6)) {
        add('الجد الصحيح', 1 / 6, '1/6',
            'استحق الجد السدس لئلا تنقصه المقاسمة عنه وفق المادة (320/أ).');
        fixed = shares.values.fold(0.0, (a, b) => a + b.share);
      }
    }
    var remainder = 1 - fixed;
    var status = 'حساب أولي وفق الورثة المدخلين';

    if (fixed > 1.0000001) {
      // العول: تخفيض جميع أصحاب الفروض بنسبة مجموع فروضهم.
      final factor = 1 / fixed;
      for (final b in shares.values) b.share *= factor;
      remainder = 0;
      status = 'المسألة عالت: خُفّضت فروض أصحابها بنسبة العول.';
      notes.add('تم تطبيق العول لأن مجموع الفروض تجاوز أصل التركة.');
    } else if (remainder > 0) {
      final residueGroup = _residuary(i, hasDesc, hasMaleDesc, shares, remainder);
      if (residueGroup != null) {
        final weights = residueGroup.weights;
        final totalWeight = weights.values.fold(0, (a, b) => a + b);
        for (final entry in weights.entries) {
          final amount = remainder * entry.value / totalWeight;
          final old = shares[entry.key];
          shares[entry.key] = _Bucket((old?.share ?? 0) + amount, 'عصبة', residueGroup.reason);
        }
        remainder = 0;
        notes.add(residueGroup.reason);
      } else {
        // الرد في القانون اليمني يكون على أصحاب الفروض غير الزوجين عند عدم وجود عاصب.
        final eligible = shares.entries.where((e) => e.key != 'الزوج' && !e.key.startsWith('الزوجات')).toList();
        final eligibleTotal = eligible.fold(0.0, (a, e) => a + e.value.share);
        if (eligibleTotal > 0) {
          for (final e in eligible) {
            e.value.share += remainder * e.value.share / eligibleTotal;
          }
          status = 'رَدّ: أُعيد الباقي إلى أصحاب الفروض غير الزوجين بنسبة فروضهم.';
          notes.add('تم تطبيق الرد وفق المادة 325.');
          remainder = 0;
        }
      }
    }

    // تحديث كسر كل وارث بعد العول أو الرد؛ لا نعرض الفرض الأصلي إذا تغير نصيبه.
    String exactFraction(double value) {
      if (value.abs() < 0.0000001) return '0';
      for (var denominator = 1; denominator <= 10000; denominator++) {
        final numerator = (value * denominator).round();
        if ((value - numerator / denominator).abs() < 0.0000000001) {
          int gcd(int a, int b) => b == 0 ? a : gcd(b, a % b);
          final divisor = gcd(numerator.abs(), denominator);
          return '${numerator ~/ divisor}/${denominator ~/ divisor}';
        }
      }
      return '${(value * 100).toStringAsFixed(3)}%';
    }
    for (final bucket in shares.values) {
      bucket.fraction = exactFraction(bucket.share);
    }

    // عرض الحجب بعد الحساب فقط: لا نخفي أي وارث أثناء الإدخال.
    final output = <HeirShare>[];

    List<String> individualDetails(String name, double totalAmount) {
      String money(double value) => '${value.toStringAsFixed(2)} ريال';
      if (name.startsWith('الجدات (') && eligibleGrandmothers.isNotEmpty) {
        final each = totalAmount / eligibleGrandmothers.length;
        return eligibleGrandmothers.map((name) => '$name: ${money(each)}').toList();
      }
      if (i.deceasedMale && name.startsWith('الزوجات (') && i.wives > 0) {
        final each = totalAmount / i.wives;
        return List.generate(i.wives, (index) => 'الزوجة ${index + 1}: ${money(each)}');
      }
      if (name.startsWith('الأبناء والبنات (') && (i.sons > 0 || i.daughters > 0)) {
        final totalShares = i.sons * 2 + i.daughters;
        final unit = totalShares == 0 ? 0.0 : totalAmount / totalShares;
        return [
          ...List.generate(i.sons, (index) => 'الابن ${index + 1}: ${money(unit * 2)} — سهمان'),
          ...List.generate(i.daughters, (index) => 'البنت ${index + 1}: ${money(unit)} — سهم واحد'),
        ];
      }
      if (name.startsWith('أبناء وبنات الابن (') && (i.sonsOfSon > 0 || i.daughtersOfSon > 0)) {
        final totalShares = i.sonsOfSon * 2 + i.daughtersOfSon;
        final unit = totalShares == 0 ? 0.0 : totalAmount / totalShares;
        return [
          ...List.generate(i.sonsOfSon, (index) => 'ابن الابن ${index + 1}: ${money(unit * 2)} — سهمان'),
          ...List.generate(i.daughtersOfSon, (index) => 'بنت الابن ${index + 1}: ${money(unit)} — سهم واحد'),
        ];
      }
      if (name.startsWith('الإخوة والأخوات الأشقاء (') && (i.fullBrothers > 0 || i.fullSisters > 0)) {
        final totalShares = i.fullBrothers * 2 + i.fullSisters;
        final unit = totalShares == 0 ? 0.0 : totalAmount / totalShares;
        return [
          ...List.generate(i.fullBrothers, (index) => 'الأخ الشقيق ${index + 1}: ${money(unit * 2)} — سهمان'),
          ...List.generate(i.fullSisters, (index) => 'الأخت الشقيقة ${index + 1}: ${money(unit)} — سهم واحد'),
        ];
      }
      if (name.startsWith('الإخوة والأخوات لأب (') && (i.paternalBrothers > 0 || i.paternalSisters > 0)) {
        final totalShares = i.paternalBrothers * 2 + i.paternalSisters;
        final unit = totalShares == 0 ? 0.0 : totalAmount / totalShares;
        return [
          ...List.generate(i.paternalBrothers, (index) => 'الأخ لأب ${index + 1}: ${money(unit * 2)} — سهمان'),
          ...List.generate(i.paternalSisters, (index) => 'الأخت لأب ${index + 1}: ${money(unit)} — سهم واحد'),
        ];
      }
      if (name.startsWith('أبناء الإخوة الأشقاء (') && i.fullBrotherSons > 0) {
        final each = totalAmount / i.fullBrotherSons;
        return List.generate(i.fullBrotherSons, (index) => 'ابن الأخ الشقيق ${index + 1}: ${money(each)}');
      }
      if (name.startsWith('أبناء الإخوة لأب (') && i.paternalBrotherSons > 0) {
        final each = totalAmount / i.paternalBrotherSons;
        return List.generate(i.paternalBrotherSons, (index) => 'ابن الأخ لأب ${index + 1}: ${money(each)}');
      }
      if (name.startsWith('الإخوة والأخوات لأم (') && i.maternalSiblings > 0) {
        final each = totalAmount / i.maternalSiblings;
        return List.generate(i.maternalSiblings, (index) => 'الوارث لأم ${index + 1}: ${money(each)} — سهم واحد');
      }
      if (name.startsWith('الأخوات الشقيقات (') && i.fullSisters > 0) {
        final each = totalAmount / i.fullSisters;
        return List.generate(i.fullSisters, (index) => 'الأخت الشقيقة ${index + 1}: ${money(each)}');
      }
      if (name.startsWith('الأخوات لأب (') && i.paternalSisters > 0) {
        final each = totalAmount / i.paternalSisters;
        return List.generate(i.paternalSisters, (index) => 'الأخت لأب ${index + 1}: ${money(each)}');
      }
      return const [];
    }

    shares.forEach((name, b) {
      if (b.share > 0.0000001) {
        final amount = i.estate * b.share;
        output.add(HeirShare(name, b.fraction, amount, details: individualDetails(name, amount)));
      }
    });
    final blocked = <HeirShare>[];
    void blockedIf(bool condition, String name, String reason) {
      if (condition) blocked.add(HeirShare('$name — $reason', 'محجوب', 0));
    }
    if (hasMaleDesc) {
      blockedIf(i.fullUncles > 0, 'الأعمام الأشقاء', 'محجوبون بالفرع الوارث الذكر.');
      blockedIf(i.paternalUncles > 0, 'الأعمام لأب', 'محجوبون بالفرع الوارث الذكر.');
      blockedIf(i.fullMaleCousins > 0, 'أبناء الأعمام الأشقاء', 'محجوبون بالفرع الوارث الذكر.');
      blockedIf(i.paternalMaleCousins > 0, 'أبناء الأعمام لأب', 'محجوبون بالفرع الوارث الذكر.');
      blockedIf(i.fullBrothers > 0 || i.fullSisters > 0, 'الإخوة والأخوات الأشقاء', 'محجوبون بالفرع الوارث الذكر.');
      blockedIf(i.paternalBrothers > 0 || i.paternalSisters > 0, 'الإخوة والأخوات لأب', 'محجوبون بالفرع الوارث الذكر.');
      blockedIf(i.fullBrotherSons > 0, 'أبناء الإخوة الأشقاء', 'محجوبون بالفرع الوارث الذكر.');
      blockedIf(i.paternalBrotherSons > 0, 'أبناء الإخوة لأب', 'محجوبون بالفرع الوارث الذكر.');
    } else {
      if (i.father) {
        blockedIf(i.fullBrothers > 0 || i.fullSisters > 0, 'الإخوة والأخوات الأشقاء', 'محجوبون بالأب.');
        blockedIf(i.paternalBrothers > 0 || i.paternalSisters > 0, 'الإخوة والأخوات لأب', 'محجوبون بالأب.');
        blockedIf(i.fullBrotherSons > 0, 'أبناء الإخوة الأشقاء', 'محجوبون بالأب.');
        blockedIf(i.paternalBrotherSons > 0, 'أبناء الإخوة لأب', 'محجوبون بالأب.');
      } else {
        blockedIf(i.fullBrotherSons > 0 && i.paternalBrotherSons > 0, 'أبناء الإخوة لأب', 'محجوبون بابن الأخ الشقيق الأقرب.');
        if (i.grandfather) {
          blockedIf(i.fullBrotherSons > 0, 'أبناء الإخوة الأشقاء', 'محجوبون بالجد الصحيح.');
          blockedIf(i.paternalBrotherSons > 0, 'أبناء الإخوة لأب', 'محجوبون بالجد الصحيح.');
        }
        if (i.fullBrothers > 0) {
          blockedIf(i.paternalBrothers > 0 || i.paternalSisters > 0, 'الإخوة والأخوات لأب', 'محجوبون بالأخ الشقيق الأقرب.');
          blockedIf(i.fullBrotherSons > 0 || i.paternalBrotherSons > 0, 'أبناء الإخوة', 'محجوبون بالأخ الأقرب.');
        } else if (i.paternalBrothers > 0) {
          blockedIf(i.fullBrotherSons > 0 || i.paternalBrotherSons > 0, 'أبناء الإخوة', 'محجوبون بالأخ لأب الأقرب.');
        } else if (i.fullSisters >= 2) {
          blockedIf(i.paternalSisters > 0, 'الأخوات لأب', 'محجوبات بالأختين الشقيقتين فأكثر.');
        } else if (i.fullSisters > 0 && (i.daughters > 0 || i.daughtersOfSon > 0)) {
          blockedIf(i.paternalBrothers > 0 || i.paternalSisters > 0, 'الإخوة والأخوات لأب', 'محجوبون بالأخت الشقيقة العاصبة مع الغير.');
        }
      }
      blockedIf(i.fullUncles > 0 && (i.father || i.grandfather || i.fullBrothers > 0 || i.paternalBrothers > 0 || i.fullBrotherSons > 0 || i.paternalBrotherSons > 0), 'الأعمام الأشقاء', 'محجوبون بعاصب أقرب.');
      blockedIf(i.paternalUncles > 0 && (i.father || i.grandfather || i.fullUncles > 0 || i.fullBrothers > 0 || i.paternalBrothers > 0 || i.fullBrotherSons > 0 || i.paternalBrotherSons > 0), 'الأعمام لأب', 'محجوبون بعاصب أقرب.');
      blockedIf(i.fullBrotherSons > 0 && (i.father || i.grandfather || i.fullBrothers > 0 || i.paternalBrothers > 0), 'أبناء الإخوة الأشقاء', 'محجوبون بأصل ذكر أو أخ أقرب.');
      blockedIf(i.paternalBrotherSons > 0 && (i.father || i.grandfather || i.fullBrothers > 0 || i.paternalBrothers > 0 || i.fullBrotherSons > 0), 'أبناء الإخوة لأب', 'محجوبون بعاصب أقرب.');
      blockedIf(i.fullMaleCousins > 0 && (i.father || i.grandfather || i.fullUncles > 0 || i.paternalUncles > 0 || i.fullBrothers > 0 || i.paternalBrothers > 0 || i.fullBrotherSons > 0 || i.paternalBrotherSons > 0), 'أبناء الأعمام الأشقاء', 'محجوبون بعاصب أقرب.');
      blockedIf(i.paternalMaleCousins > 0 && (i.father || i.grandfather || i.fullUncles > 0 || i.paternalUncles > 0 || i.fullMaleCousins > 0 || i.fullBrothers > 0 || i.paternalBrothers > 0 || i.fullBrotherSons > 0 || i.paternalBrotherSons > 0), 'أبناء الأعمام لأب', 'محجوبون بعاصب أقرب.');
    }
    blockedIf(i.grandfather && i.father, 'الجد الصحيح', 'محجوب بالأب.');
    if (i.mother && (i.maternalGrandmother || i.paternalGrandmother)) {
      blockedIf(true, 'الجدات', 'محجوبات بالأم.');
    } else if (i.father && i.paternalGrandmother) {
      blockedIf(true, 'أم الأب', 'محجوبة بالأب.');
    }
    if (i.maternalSiblings > 0 && (hasDesc || i.father || i.grandfather)) {
      blockedIf(true, 'الإخوة والأخوات لأم', 'محجوبون بالفرع الوارث أو الأصل الذكر.');
    }
    output.addAll(blocked);
    output.sort((a, b) {
      if (a.amount == 0 && b.amount != 0) return 1;
      if (a.amount != 0 && b.amount == 0) return -1;
      return b.amount.compareTo(a.amount);
    });

    if (remainder > 0.000001) notes.add('بقي جزء من التركة دون وارث مُدخل في الحاسبة؛ أضف بقية الورثة إن وجدوا.');
    final note = [
      'تنبيه: الحاسبة لا تشمل جميع صور الإرث ودرجات القرابة؛ ولا تعتمد هذه النتيجة نهائياً قبل مراجعة جميع الورثة والموانع والديون والوصايا مع مختص في الفرائض.',
      if (notes.isNotEmpty) notes.join('\n'),
    ].join('\n');

    return InheritanceResult(shares: output, status: status, note: note, steps: notes);
  }

  static _Residue? _residuary(InheritanceInput i, bool hasDesc, bool hasMaleDesc, Map<String, _Bucket> shares, double remainder) {
    if (i.sons > 0) {
      final map = <String, int>{'الأبناء والبنات (${i.sons + i.daughters})': i.sons * 2 + i.daughters};
      return _Residue(map, 'الباقي للأبناء والبنات تعصيباً، للذكر مثل حظ الأنثيين.');
    }
    if (i.sonsOfSon > 0) {
      final map = <String, int>{'أبناء وبنات الابن (${i.sonsOfSon + i.daughtersOfSon})': i.sonsOfSon * 2 + i.daughtersOfSon};
      return _Residue(map, 'الباقي لأبناء الابن وبناته تعصيباً، للذكر مثل حظ الأنثيين.');
    }
    if (i.father) {
      // الأب يأخذ الباقي بعد فرضه عند وجود بنات/بنات ابن، أو كل المال عند انفراده.
      final old = shares['الأب'];
      if (old != null) return _Residue({'الأب': 1}, 'الباقي للأب تعصيباً بعد الفرض.');
      return _Residue({'الأب': 1}, 'الأب عاصب بنفسه.');
    }
    if (i.grandfather && !i.father) {
      final old = shares['الجد الصحيح'];
      final hasSiblingClass = i.fullBrothers + i.fullSisters + i.paternalBrothers + i.paternalSisters > 0;
      final sistersOnlyWithoutDaughters = hasSiblingClass &&
          i.fullBrothers == 0 && i.paternalBrothers == 0 &&
          i.daughters == 0 && i.daughtersOfSon == 0;
      if (sistersOnlyWithoutDaughters) {
        if (old != null) return null; // أخذ الجد السدس فرضاً عند نقص الباقي.
        return _Residue({'الجد الصحيح': 1}, 'الباقي للجد الصحيح تعصيباً بعد فروض الأخوات وفق المادة (320/ب).');
      }
      if (hasSiblingClass && (i.fullBrothers + i.paternalBrothers > 0 ||
          i.daughters > 0 || i.daughtersOfSon > 0)) {
        final weights = <String, int>{};
        final siblingKey = i.fullBrothers + i.fullSisters > 0
            ? 'الإخوة والأخوات الأشقاء (${i.fullBrothers + i.fullSisters})'
            : 'الإخوة والأخوات لأب (${i.paternalBrothers + i.paternalSisters})';
        final siblingWeight = i.fullBrothers + i.fullSisters > 0
            ? i.fullBrothers * 2 + i.fullSisters
            : i.paternalBrothers * 2 + i.paternalSisters;
        if (old != null) {
          // سبق تثبيت السدس للجد؛ يوزع ما بقي على الإخوة وحدهم.
          return _Residue({siblingKey: siblingWeight},
              'استحق الجد السدس، وقُسم الباقي على الإخوة وفق المادة (320/أ).');
        }
        weights['الجد الصحيح'] = 2;
        weights[siblingKey] = siblingWeight;
        return _Residue(weights,
            'قاسم الجد الإخوة والأخوات كأخ، للذكر مثل حظ الأنثيين، مع ضمان ألا ينقص نصيبه عن السدس وفق المادة (320/أ).');
      }
      if (old != null || !hasDesc) return _Residue({'الجد الصحيح': 1}, 'الباقي للجد الصحيح تعصيباً.');
    }
    if (i.fullBrothers > 0 && !hasMaleDesc && !i.father && !i.grandfather) {
      final map = <String, int>{'الإخوة والأخوات الأشقاء (${i.fullBrothers + i.fullSisters})': i.fullBrothers * 2 + i.fullSisters};
      return _Residue(map, 'الباقي للإخوة والأخوات الأشقاء تعصيباً، للذكر مثل حظ الأنثيين.');
    }
    // الأخت الشقيقة مع البنت أو بنت الابن عصبة مع الغير، وتقدم على الإخوة لأب.
    if (i.fullSisters > 0 && !hasMaleDesc && !i.father && !i.grandfather &&
        (i.daughters > 0 || i.daughtersOfSon > 0)) {
      return _Residue({'الأخوات الشقيقات (${i.fullSisters})': i.fullSisters},
          'الأخوات الشقيقات عصبة مع الغير مع البنات أو بنات الابن.');
    }
    if (i.paternalSisters > 0 && i.paternalBrothers == 0 && !hasMaleDesc && !i.father && !i.grandfather &&
        i.fullSisters == 0 && (i.daughters > 0 || i.daughtersOfSon > 0)) {
      return _Residue({'الأخوات لأب (${i.paternalSisters})': i.paternalSisters},
          'الأخوات لأب عصبة مع الغير مع البنات عند تحقق شروط الحجب.');
    }
    if (i.paternalBrothers > 0 && !hasMaleDesc && !i.father && !i.grandfather && i.fullBrothers == 0) {
      final map = <String, int>{'الإخوة والأخوات لأب (${i.paternalBrothers + i.paternalSisters})': i.paternalBrothers * 2 + i.paternalSisters};
      return _Residue(map, 'الباقي للإخوة والأخوات لأب تعصيباً.');
    }
    // أبناء الإخوة عصبة بالنفس، ويتقدم ابن الأخ الشقيق على ابن الأخ لأب، وكلاهما قبل الأعمام.
    if (i.fullBrotherSons > 0 && !hasMaleDesc && !i.father && !i.grandfather) {
      return _Residue({'أبناء الإخوة الأشقاء (${i.fullBrotherSons})': i.fullBrotherSons},
          'الباقي لأبناء الإخوة الأشقاء تعصيباً، وهم مقدمون على الأعمام.');
    }
    if (i.paternalBrotherSons > 0 && !hasMaleDesc && !i.father && !i.grandfather && i.fullBrotherSons == 0) {
      return _Residue({'أبناء الإخوة لأب (${i.paternalBrotherSons})': i.paternalBrotherSons},
          'الباقي لأبناء الإخوة لأب تعصيباً بعد عدم وجود ابن أخ شقيق.');
    }

    // ترتيب العصبات بالنفس: العم الشقيق ثم العم لأب ثم ابن العم الشقيق ثم ابن العم لأب.
    if (i.fullUncles > 0 && !hasMaleDesc && !i.father && !i.grandfather) {
      return _Residue({'الأعمام الأشقاء (${i.fullUncles})': i.fullUncles},
          'الباقي للعم أو الأعمام الأشقاء تعصيباً.');
    }
    if (i.paternalUncles > 0 && !hasMaleDesc && !i.father && !i.grandfather && i.fullUncles == 0) {
      return _Residue({'الأعمام لأب (${i.paternalUncles})': i.paternalUncles},
          'الباقي للعم أو الأعمام لأب تعصيباً.');
    }
    if (i.fullMaleCousins > 0 && !hasMaleDesc && !i.father && !i.grandfather &&
        i.fullUncles == 0 && i.paternalUncles == 0) {
      return _Residue({'أبناء الأعمام الأشقاء (${i.fullMaleCousins})': i.fullMaleCousins},
          'الباقي لأبناء الأعمام الأشقاء تعصيباً.');
    }
    if (i.paternalMaleCousins > 0 && !hasMaleDesc && !i.father && !i.grandfather &&
        i.fullUncles == 0 && i.paternalUncles == 0 && i.fullMaleCousins == 0) {
      return _Residue({'أبناء الأعمام لأب (${i.paternalMaleCousins})': i.paternalMaleCousins},
          'الباقي لأبناء الأعمام لأب تعصيباً.');
    }
    return null;
  }
}

class _Residue {
  final Map<String, int> weights;
  final String reason;
  const _Residue(this.weights, this.reason);
}
