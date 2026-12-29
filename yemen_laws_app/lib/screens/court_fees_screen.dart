import 'package:flutter/material.dart';
import '../services/court_fees_engine.dart';

const _gold = Color(0xFFD4AF6A), _goldLight = Color(0xFFF1D9A0), _panel = Color(0xFF171310), _line = Color(0xFF51412D);

class CourtFeesScreen extends StatefulWidget {
  const CourtFeesScreen({super.key});
  @override
  State<CourtFeesScreen> createState() => _CourtFeesScreenState();
}
class _CourtFeesScreenState extends State<CourtFeesScreen> {
  String _category = 'دعوى جديدة';
  CourtFeeKind _fixedKind = CourtFeeKind.appeal;
  final _amount = TextEditingController();
  final _currency = TextEditingController(text: 'ريال يمني');
  final _rate = TextEditingController();
  bool _showResult = false;
  bool _claimIsPriced = true;
  @override
  void dispose() { _amount.dispose(); _currency.dispose(); _rate.dispose(); super.dispose(); }
  bool get _isValueClaim => _category == 'دعوى جديدة';
  CourtFeeRule get _rule => ruleFor(_fixedKind);

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('حاسبة الرسوم القضائية')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _intro(),
        const SizedBox(height: 14),
        _section(title: 'ما نوع المعاملة؟', child: DropdownButtonFormField<String>(
          value: _category, isExpanded: true,
          items: const [
            DropdownMenuItem(value: 'دعوى جديدة', child: Text('رفع دعوى جديدة')),
            DropdownMenuItem(value: 'طعن', child: Text('طعن أو استئناف')),
            DropdownMenuItem(value: 'طلب أثناء سير الدعوى', child: Text('طلب أثناء سير الدعوى')),
            DropdownMenuItem(value: 'تنفيذ', child: Text('طلب تنفيذ أو إجراء تنفيذي')),
            DropdownMenuItem(value: 'أحوال شخصية', child: Text('طلب في الأحوال الشخصية')),
          ],
          onChanged: (v) => setState(() { _category = v ?? 'دعوى جديدة'; _showResult = false; }),
        )),
        const SizedBox(height: 12),
        if (_isValueClaim) _valueClaimForm() else _fixedFeeForm(),
        if (_showResult) ...[const SizedBox(height: 12), _resultCard()],
        _legalNotice(),
      ]),
    ),
  );

  Widget _intro() => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [Color(0xFF302116), _panel]), border: Border.all(color: _line)),
    child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(Icons.calculate_rounded, color: _gold, size: 27), SizedBox(width: 9), Text('احسب الرسم بخطوات بسيطة', style: TextStyle(color: _goldLight, fontSize: 17, fontWeight: FontWeight.w800))]),
      SizedBox(height: 8),
      Text('اختر المعاملة، وأجب عن الخانات الظاهرة. سيعرض التطبيق الرسم ومادته القانونية متى كانت طريقة الحساب محسومة.', style: TextStyle(color: Color(0xFFC7BDAF), height: 1.6, fontSize: 12.5)),
    ]),
  );

  Widget _valueClaimForm() => _section(title: 'بيانات الدعوى', child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('هل الدعوى مقدرة القيمة؟', style: TextStyle(fontWeight: FontWeight.w700)),
    const SizedBox(height: 8),
    DropdownButtonFormField<bool>(
      value: _claimIsPriced,
      items: const [
        DropdownMenuItem(value: true, child: Text('نعم، لها قيمة مالية محددة')),
        DropdownMenuItem(value: false, child: Text('لا، غير مقدرة القيمة')),
      ],
      onChanged: (v) => setState(() { _claimIsPriced = v ?? true; _showResult = false; }),
    ),
    if (_claimIsPriced) ...[
      const SizedBox(height: 12),
      TextField(controller: _amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() => _showResult = false), decoration: const InputDecoration(labelText: 'قيمة المطالبة', hintText: 'أدخل المبلغ', prefixIcon: Icon(Icons.payments_outlined))),
      const SizedBox(height: 12),
      TextField(controller: _currency, onChanged: (_) => setState(() => _showResult = false), decoration: const InputDecoration(labelText: 'العملة', prefixIcon: Icon(Icons.currency_exchange_rounded))),
      const SizedBox(height: 12),
      TextField(controller: _rate, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() => _showResult = false), decoration: const InputDecoration(labelText: 'سعر الصرف مقابل الريال اليمني (عند الحاجة)', hintText: 'وفق السعر المعتمد قانوناً')),
    ] else ...[
      const SizedBox(height: 10),
      const Text('هذه الدعوى لا تُعامل كدعوى مقدرة القيمة في هذه الحاسبة. يلزم الرجوع إلى النص وتقدير قلم المحكمة قبل تحديد الرسم.', style: TextStyle(color: _goldLight, fontSize: 12, height: 1.5)),
    ],
    const SizedBox(height: 10),
    const Text(valueBasedFeeStatus, style: TextStyle(color: _goldLight, fontSize: 12, height: 1.5)),
    const Text('لن يصدر التطبيق مبلغاً غير موثوق. يجب اعتماد طريقة تطبيق شرائح المادة (5) قبل تفعيل الحساب.', style: TextStyle(color: Color(0xFFB7AFA2), fontSize: 11.5, height: 1.5)),
  ]));

  Widget _fixedFeeForm() {
    final options = _category == 'طعن'
      ? courtFeeRules.where((r) => [CourtFeeKind.appeal, CourtFeeKind.cassation, CourtFeeKind.reconsideration, CourtFeeKind.constitutionalChallenge, CourtFeeKind.correctionOrInterpretation, CourtFeeKind.stayExecutionWithCassation].contains(r.kind)).toList()
      : _category == 'تنفيذ'
        ? courtFeeRules.where((r) => [CourtFeeKind.executionRequest, CourtFeeKind.executionObjection, CourtFeeKind.auction].contains(r.kind)).toList()
        : _category == 'أحوال شخصية'
          ? courtFeeRules.where((r) => r.kind == CourtFeeKind.estateDivision).toList()
          : courtFeeRules.where((r) => [CourtFeeKind.certifiedCopy, CourtFeeKind.inspectionOrExpertOrOath].contains(r.kind)).toList();
    if (!options.any((r) => r.kind == _fixedKind)) _fixedKind = options.first.kind;
    return _section(title: 'حدد الإجراء المطلوب', child: Column(children: [
      DropdownButtonFormField<CourtFeeKind>(
        value: _fixedKind, isExpanded: true,
        decoration: const InputDecoration(prefixIcon: Icon(Icons.receipt_long_outlined)),
        items: options.map((r) => DropdownMenuItem(value: r.kind, child: Text(r.label, overflow: TextOverflow.ellipsis))).toList(),
        onChanged: (v) => setState(() { _fixedKind = v ?? options.first.kind; _showResult = false; }),
      ),
      const SizedBox(height: 12),
      SizedBox(width: double.infinity, child: FilledButton.icon(
        onPressed: () => setState(() => _showResult = true),
        icon: const Icon(Icons.calculate_outlined), label: const Text('اعرض الرسم'),
        style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black),
      )),
    ]));
  }

  Widget _resultCard() {
    if (_isValueClaim) return _section(title: 'حالة الحساب', child: Text(_claimIsPriced ? valueBasedFeeStatus : 'الدعوى غير مقدرة القيمة وفق اختيارك. لا يمكن إصدار مبلغ نهائي آلي قبل تحديد الرسم الواجب تطبيقه وفق القانون وتقدير المحكمة.', style: const TextStyle(color: _goldLight, height: 1.6)));
    final rule = _rule;
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: _gold.withOpacity(.65))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('الرسم المحدد في الجدول', style: TextStyle(color: Color(0xFFC7BDAF), fontSize: 12)),
        const SizedBox(height: 5),
        Text('${rule.amountYER} ريال يمني', style: const TextStyle(color: _goldLight, fontSize: 25, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(rule.label, style: const TextStyle(fontWeight: FontWeight.w700)),
        Text('السند القانوني: المادة (${rule.article}) من قانون الرسوم القضائية.', style: const TextStyle(color: _gold, fontSize: 12, height: 1.6)),
      ]),
    );
  }

  Widget _section({required String title, required Widget child}) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(17), border: Border.all(color: _line)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: _goldLight, fontWeight: FontWeight.w800, fontSize: 15)),
      const SizedBox(height: 12), child,
    ]),
  );

  Widget _legalNotice() => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 24),
    child: Text('تنبيه: نسخة أولية. قد تتعدد الرسوم بتعدد الطلبات أو ترد إعفاءات أو أحكام خاصة. هذا الناتج ليس إيصالاً رسمياً ولا بديلاً عن تقدير قلم المحكمة.', style: TextStyle(color: Colors.orange.shade200, fontSize: 11.5, height: 1.6)),
  );
}
