import 'package:flutter/material.dart';
import '../services/court_fees_engine.dart';

const _gold = Color(0xFFD4AF6A);
const _goldLight = Color(0xFFF1D9A0);
const _panel = Color(0xFF171310);
const _line = Color(0xFF51412D);

class CourtFeesScreen extends StatefulWidget {
  const CourtFeesScreen({super.key});
  @override
  State<CourtFeesScreen> createState() => _CourtFeesScreenState();
}

class _CourtFeesScreenState extends State<CourtFeesScreen> {
  static const _modes = [
    'دعوى معلومة القيمة',
    'رسم ثابت أو إجراء قضائي',
    'تسوية إفلاس خارج المحكمة (1%)',
    'أتعاب الأمين الرسمي على صافي الأصول',
  ];

  final _amount = TextEditingController();
  final _rate = TextEditingController();
  String _mode = _modes.first;
  bool _foreignCurrency = false;
  ClaimDomain _domain = ClaimDomain.civil;
  CourtFeeKind _kind = CourtFeeKind.nonValuableClaim;
  ValueBasedFeeResult? _valueResult;
  CourtFeeRule? _fixedResult;
  double? _specialFee;
  String? _specialLabel;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _rate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('حاسبة الرسوم القضائية')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _intro(),
        const SizedBox(height: 14),
        _section(title: 'نوع الحساب', child: DropdownButtonFormField<String>(
          value: _mode,
          isExpanded: true,
          items: _modes.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
          onChanged: (v) => setState(() { _mode = v ?? _modes.first; _clearResult(); }),
        )),
        const SizedBox(height: 12),
        if (_mode == _modes[0]) _valueClaimForm()
        else if (_mode == _modes[1]) _fixedFeeForm()
        else _bankruptcyPercentageForm(),
        if (_valueResult != null || _fixedResult != null || _specialFee != null) ...[
          const SizedBox(height: 12),
          _resultCard(),
        ],
        _legalNotice(),
      ]),
    ),
  );

  Widget _intro() => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(colors: [Color(0xFF302116), _panel]),
      border: Border.all(color: _line),
    ),
    child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(Icons.calculate_rounded, color: _gold, size: 27),
        SizedBox(width: 9),
        Text('تقدير الرسوم وفق القانون المعدل',
          style: TextStyle(color: _goldLight, fontSize: 16, fontWeight: FontWeight.w800)),
      ]),
      SizedBox(height: 8),
      Text('وفق قانون الرسوم القضائية رقم (26) لسنة 2013م وتعديلاته، ومنها القانون رقم (3) لسنة 2022م.',
        style: TextStyle(color: Color(0xFFC7BDAF), height: 1.6, fontSize: 12.5)),
    ]),
  );

  Widget _valueClaimForm() => _section(
    title: 'بيانات الدعوى معلومة القيمة',
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      DropdownButtonFormField<ClaimDomain>(
        value: _domain,
        decoration: const InputDecoration(labelText: 'طبيعة المنازعة'),
        items: const [
          DropdownMenuItem(value: ClaimDomain.civil, child: Text('مدنية')),
          DropdownMenuItem(value: ClaimDomain.commercial, child: Text('تجارية')),
          DropdownMenuItem(value: ClaimDomain.administrative, child: Text('إدارية')),
        ],
        onChanged: (v) => setState(() { _domain = v ?? ClaimDomain.civil; _clearResult(); }),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _amount,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(labelText: 'قيمة المطالبة', hintText: 'أدخل المبلغ'),
        onChanged: (_) => setState(_clearResult),
      ),
      Material(
        color: _panel,
        borderRadius: BorderRadius.circular(10),
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _foreignCurrency,
          title: const Text('المطالبة بعملة أجنبية'),
          subtitle: const Text('أدخل سعر البنك المركزي اليمني'),
          onChanged: (v) => setState(() { _foreignCurrency = v; _clearResult(); }),
        ),
      ),
      if (_foreignCurrency)
        TextField(
          controller: _rate,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'سعر العملة الأجنبية بالريال اليمني',
            hintText: 'عدد الريالات لكل وحدة من العملة',
          ),
          onChanged: (_) => setState(_clearResult),
        ),
      const SizedBox(height: 12),
      _actionButton('احسب الرسم', _calculateValueClaim),
      if (_error != null) _errorText(),
      const SizedBox(height: 8),
      Text(
        _domain == ClaimDomain.commercial
          ? 'في المنازعات التجارية تطبق نسبة الشريحة التي تقع فيها قيمة الدعوى على كامل القيمة وفق المادة (5/1).'
          : 'في المنازعات المدنية والإدارية تطبق الشرائح تصاعدياً وفق المادة (5/2)، مع حد أقصى 200,000 ريال للدعاوى المدنية وحدها.',
        style: const TextStyle(color: _goldLight, fontSize: 11.5, height: 1.5),
      ),
    ]),
  );

  Widget _fixedFeeForm() => _section(
    title: 'اختر نوع الدعوى أو الإجراء',
    child: Column(children: [
      DropdownButtonFormField<CourtFeeKind>(
        value: _kind,
        isExpanded: true,
        items: courtFeeRules.map((r) => DropdownMenuItem(
          value: r.kind,
          child: Text(r.label, overflow: TextOverflow.ellipsis),
        )).toList(),
        onChanged: (v) => setState(() { _kind = v ?? CourtFeeKind.nonValuableClaim; _clearResult(); }),
      ),
      const SizedBox(height: 12),
      _actionButton('اعرض الرسم', _calculateFixedFee),
    ]),
  );

  Widget _bankruptcyPercentageForm() => _section(
    title: _mode == _modes[2] ? 'قيمة الموجودات الصالحة للتوزيع' : 'صافي أصول التفليسة المحولة إلى نقود',
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(
        controller: _amount,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(
          labelText: 'القيمة بالريال اليمني',
          hintText: 'أدخل قيمة الأصول',
        ),
        onChanged: (_) => setState(_clearResult),
      ),
      const SizedBox(height: 12),
      _actionButton('احسب الرسم', _calculateBankruptcyFee),
      if (_error != null) _errorText(),
      const SizedBox(height: 8),
      Text(
        _mode == _modes[2]
          ? 'المادة (15/2/ك): نسبة 1% من قيمة الموجودات المقدرة صالحة للتوزيع على الدائنين غير المضمونين عند إقرار التصالح أو التسوية خارج المحكمة.'
          : 'المادة (15/2/ل): يحسب الرسم النسبي على صافي الموجودات التي تحولت إلى نقود بعد خصم ما يدفع للدائنين المضمونة ديونهم.',
        style: const TextStyle(color: _goldLight, fontSize: 11.5, height: 1.5),
      ),
    ]),
  );

  Widget _errorText() => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(_error!, style: const TextStyle(color: Colors.redAccent)),
  );

  Widget _actionButton(String label, VoidCallback action) => SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      onPressed: action,
      icon: const Icon(Icons.calculate_outlined),
      label: Text(label),
      style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black),
    ),
  );

  void _calculateValueClaim() {
    setState(() {
      _clearResult();
      final amount = _parseNumber(_amount.text);
      final rate = _foreignCurrency ? _parseNumber(_rate.text) : 1.0;
      if (amount == null || amount <= 0) {
        _error = 'أدخل قيمة مطالبة صحيحة أكبر من صفر.';
        return;
      }
      if (rate == null || rate <= 0) {
        _error = 'أدخل سعر الصرف المعتمد من البنك المركزي اليمني.';
        return;
      }
      try {
        _valueResult = calculateValueBasedFee(
          claimAmount: amount,
          domain: _domain,
          exchangeRateToYER: rate,
        );
      } on ArgumentError catch (e) {
        _error = e.message?.toString() ?? 'تعذر حساب الرسم.';
      }
    });
  }

  void _calculateFixedFee() {
    setState(() { _clearResult(); _fixedResult = ruleFor(_kind); });
  }

  void _calculateBankruptcyFee() {
    setState(() {
      _clearResult();
      final amount = _parseNumber(_amount.text);
      if (amount == null || !amount.isFinite || amount < 0) {
        _error = 'أدخل قيمة أصول صحيحة غير سالبة.';
        return;
      }
      if (_mode == _modes[2]) {
        _specialFee = calculateBankruptcySettlementDistributionFee(
          distributableAssetsYER: amount,
        );
        _specialLabel = 'رسم 1% وفق المادة (15/2/ك).';
      } else {
        _specialFee = calculateBankruptcyOfficialTrusteeFee(netAssetsYER: amount);
        _specialLabel = 'الرسم النسبي وفق المادة (15/2/ل) والمواد (5) و(6).';
      }
    });
  }

  void _clearResult() {
    _valueResult = null;
    _fixedResult = null;
    _specialFee = null;
    _specialLabel = null;
    _error = null;
  }

  double? _parseNumber(String value) {
    var s = value.trim();
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    for (var i = 0; i < 10; i++) {
      s = s.replaceAll(arabic[i], '$i').replaceAll(persian[i], '$i');
    }
    return double.tryParse(s.replaceAll(',', '').replaceAll('٬', '').replaceAll('٫', '.'));
  }

  String _money(double value) => value.round().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );

  Widget _resultCard() {
    if (_valueResult != null) {
      final r = _valueResult!;
      return _section(title: 'نتيجة تقدير الرسم', child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_money(r.feeYER) + ' ريال يمني',
            style: const TextStyle(color: _goldLight, fontSize: 25, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text('قيمة الدعوى بعد التحويل: ' + _money(r.claimValueYER) + ' ريال يمني'),
          const Text('السند القانوني: المادة (5) المعدلة بالقانون رقم (3) لسنة 2022م.',
            style: TextStyle(color: _gold, fontSize: 12, height: 1.6)),
          if (r.domain == ClaimDomain.civil)
            const Text('يطبق سقف 200,000 ريال على الدعاوى المدنية فقط.',
              style: TextStyle(color: Color(0xFFC7BDAF), fontSize: 11.5)),
        ],
      ));
    }
    if (_specialFee != null) {
      return _section(title: 'نتيجة حساب رسوم الإفلاس', child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_money(_specialFee!) + ' ريال يمني',
            style: const TextStyle(color: _goldLight, fontSize: 25, fontWeight: FontWeight.w900)),
          Text(_specialLabel ?? ''),
        ],
      ));
    }
    final r = _fixedResult!;
    return _section(
      title: r.exempt ? 'إعفاء أو عدم استحقاق رسم جديد' : 'الرسم المحدد',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(r.exempt ? 'لا رسم' : _money(r.amountYER.toDouble()) + ' ريال يمني',
          style: const TextStyle(color: _goldLight, fontSize: 25, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(r.label, style: const TextStyle(fontWeight: FontWeight.w700)),
        Text('السند القانوني: المادة (' + r.article.toString() + ') من قانون الرسوم القضائية.',
          style: const TextStyle(color: _gold, fontSize: 12, height: 1.6)),
        if (r.note != null)
          Text(r.note!, style: const TextStyle(color: Color(0xFFC7BDAF), fontSize: 11.5, height: 1.5)),
      ]),
    );
  }

  Widget _section({required String title, required Widget child}) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(17), border: Border.all(color: _line)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: _goldLight, fontWeight: FontWeight.w800, fontSize: 15)),
      const SizedBox(height: 12),
      child,
    ]),
  );

  Widget _legalNotice() => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 24),
    child: Text(
      'تنبيه: الحاسبة أداة تقديرية وليست إيصالاً رسمياً. لا تحسم وحدها الطلبات المتعددة أو المنازعات الحسابية أو تقدير العقارات والمنقولات أو الإعفاءات التي تتطلب قرار المحكمة. تراعى المواد (7) و(8) و(11) و(12) و(29) و(33) و(34) بحسب ظروف الدعوى. ولا تمثل نسبة صندوق دعم القضاء (30%) رسماً إضافياً على المكلف.',
      style: TextStyle(color: Colors.orange.shade200, fontSize: 11.5, height: 1.6),
    ),
  );
}
