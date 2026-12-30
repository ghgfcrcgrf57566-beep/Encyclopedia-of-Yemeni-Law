import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

const _gold = Color(0xFFD4AF6A);
const _goldLight = Color(0xFFF1D9A0);
const _panel = Color(0xFF171310);
const _line = Color(0xFF51412D);

class GovernmentContactsScreen extends StatefulWidget {
  const GovernmentContactsScreen({super.key});

  @override
  State<GovernmentContactsScreen> createState() => _GovernmentContactsScreenState();
}

class _GovernmentContactsScreenState extends State<GovernmentContactsScreen> {
  final _search = TextEditingController();
  String _category = 'الكل';

  static const _contacts = <_GovernmentContact>[
    _GovernmentContact('وزارة العدل وحقوق الإنسان', '8007700', 'شكاوى ضد الموظفين الإداريين بالمحاكم والوزارة والأمناء الشرعيين', 'القضاء والعدالة', true, 'مؤكد من إعلان الوزارة 5 ديسمبر 2025', 'https://moj.gov.ye/'),
    _GovernmentContact('مكتب النائب العام', '776660100', 'بلاغات ضد موظفي وأعضاء النيابة أثناء الدوام الرسمي', 'القضاء والعدالة', true, 'مؤكد في إعلان الإعلام القضائي 5 ديسمبر 2025', 'https://t.me/mojyemen'),
    _GovernmentContact('المحكمة العليا', '01230550', 'الاستفسار عن القضايا وخدمة الجمهور أثناء الدوام الرسمي', 'القضاء والعدالة', true, 'مؤكد في إعلان الإعلام القضائي 5 ديسمبر 2025', 'https://t.me/mojyemen'),
    _GovernmentContact('وزارة العدل - تيليجرام', '773000922', 'قناة تواصل منشورة في الموقع الرسمي؛ ليس رقماً هاتفياً للاتصال', 'القضاء والعدالة', true, 'من صفحة التواصل الرسمية', 'https://moj.gov.ye/ContactUsICH'),
    _GovernmentContact('هيئة مكافحة الفساد', '800118', 'بلاغات الفساد المالي والإداري والإثراء غير المشروع', 'الرقابة ومكافحة الفساد', false, 'ورد في إعلان سابق؛ يلزم تأكيد استمرار الرقم', 'https://moj.gov.ye/'),
    _GovernmentContact('رئاسة الجمهورية - بوابة الشكاوى', '8009080', 'الشكاوى الحكومية العامة', 'الشكاوى الحكومية', false, 'رقم منشور في أدلة سابقة؛ يحتاج إلى إعادة تحقق', 'https://shakwa.topresidency.net/main2'),
    _GovernmentContact('مصلحة الأحوال المدنية', '8000185', 'الاستعلام والشكاوى والخدمات المدنية', 'الخدمات الحكومية', false, 'رقم منشور سابقاً؛ يحتاج إلى تأكيد الجهة', ''),
    _GovernmentContact('البنك المركزي اليمني', '8006800', 'شكاوى البنوك والصرافين والمخالفات المصرفية', 'الخدمات المالية', false, 'رقم منشور سابقاً؛ يحتاج إلى تأكيد الجهة', 'https://www.cby-ye.com/'),
    _GovernmentContact('مصلحة الضرائب', '8000033', 'استفسارات وشكاوى ضريبية', 'الخدمات المالية', false, 'رقم منشور سابقاً؛ يحتاج إلى تأكيد الجهة', ''),
    _GovernmentContact('مصلحة الضرائب', '8000233', 'مركز اتصال واستفسارات ضريبية', 'الخدمات المالية', false, 'رقم منشور سابقاً؛ يحتاج إلى تأكيد الجهة', ''),
    _GovernmentContact('مصلحة الجمارك', '8000013', 'خدمة العملاء والشكاوى الجمركية', 'الخدمات المالية', false, 'رقم منشور سابقاً؛ يحتاج إلى تأكيد الجهة', ''),
    _GovernmentContact('البلاغ عن التهريب', '8001313', 'بلاغات مكافحة التهريب - الجهة المعلنة: الضرائب والجمارك', 'الرقابة ومكافحة الفساد', false, 'رقم منشور سابقاً؛ يحتاج إلى تأكيد الجهة', ''),
    _GovernmentContact('وزارة الاقتصاد والصناعة والاستثمار', '174', 'بلاغات مخالفات الأسعار والممارسات التجارية', 'الخدمات الحكومية', false, 'رقم منشور سابقاً؛ يحتاج إلى تأكيد الجهة', ''),
    _GovernmentContact('التأمينات والمعاشات', '8000123', 'استفسارات وشكاوى المتقاعدين والمستفيدين', 'الخدمات الحكومية', false, 'رقم منشور سابقاً؛ يحتاج إلى تأكيد الجهة', ''),
    _GovernmentContact('وزارة الزراعة والري', '8000304', 'استفسارات وشكاوى المزارعين', 'الخدمات الحكومية', false, 'رقم منشور سابقاً؛ يحتاج إلى تأكيد الجهة', ''),
    _GovernmentContact('الأمن السيبراني', '155', 'بلاغات الجرائم الإلكترونية والابتزاز الرقمي', 'الطوارئ والبلاغات', false, 'رقم منشور سابقاً؛ تحقق من التشغيل قبل الاعتماد', ''),
    _GovernmentContact('النجدة', '199', 'البلاغات الأمنية', 'الطوارئ والبلاغات', false, 'رقم متداول في أدلة الخدمات؛ تحقق من الإتاحة', ''),
    _GovernmentContact('الدفاع المدني', '191', 'الحوادث والكوارث والإنقاذ', 'الطوارئ والبلاغات', false, 'رقم متداول في أدلة الخدمات؛ تحقق من الإتاحة', ''),
    _GovernmentContact('شرطة المرور', '194', 'البلاغات والاستفسارات المرورية', 'الطوارئ والبلاغات', false, 'رقم منشور في قنوات إعلام مروري؛ تحقق من الإتاحة', ''),
    _GovernmentContact('الإسعاف', '195', 'طوارئ الإسعاف', 'الطوارئ والبلاغات', false, 'رقم وارد في أدلة عامة؛ تحقق من الإتاحة', ''),
    _GovernmentContact('الإطفاء', '179', 'طوارئ الإطفاء', 'الطوارئ والبلاغات', false, 'رقم وارد في أدلة عامة؛ تحقق من الإتاحة', ''),
    _GovernmentContact('طوارئ المياه والصرف الصحي', '171', 'بلاغات المياه والصرف الصحي', 'الطوارئ والبلاغات', false, 'رقم وارد في أدلة عامة؛ تحقق من الإتاحة', ''),
    _GovernmentContact('طوارئ الكهرباء', '177', 'بلاغات أعطال الكهرباء', 'الطوارئ والبلاغات', false, 'رقم وارد في أدلة عامة؛ تحقق من الإتاحة', ''),
    _GovernmentContact('شكاوى الهاتف', '117', 'شكاوى خدمات الهاتف', 'الخدمات الحكومية', false, 'رقم وارد في أدلة عامة؛ تحقق من الإتاحة', ''),
    _GovernmentContact('وزارة الداخلية', '189', 'بلاغات تجاوزات منتسبي الوزارة', 'الطوارئ والبلاغات', false, 'من قائمة منشورة عام 2019؛ قد يكون قديماً', ''),
    _GovernmentContact('وزارة الداخلية - بلاغات الغاز', '8000188', 'بلاغات التلاعب بأسعار الغاز واحتكاره وفق الإعلان القديم', 'الخدمات الحكومية', false, 'من قائمة منشورة عام 2019؛ لا يعتمد دون تأكيد حديث', ''),
    _GovernmentContact('وزارة التربية والتعليم', '01252732', 'الشكاوى والتظلمات', 'الخدمات الحكومية', false, 'من قائمة منشورة عام 2019؛ قد يكون قديماً', ''),
    _GovernmentContact('هيئة تنظيم شؤون النقل البري', '8000007', 'شكاوى الابتزاز والرسوم المخالفة', 'الخدمات الحكومية', false, 'من قائمة منشورة عام 2019؛ قد يكون قديماً', ''),
    _GovernmentContact('شركة النفط', '01836552', 'شكاوى ومتابعة الشركة', 'الخدمات الحكومية', false, 'من قائمة منشورة عام 2019؛ قد يكون قديماً', ''),
    _GovernmentContact('شركة النفط', '01836553', 'رقم إضافي لغرفة المتابعة', 'الخدمات الحكومية', false, 'من قائمة منشورة عام 2019؛ قد يكون قديماً', ''),
    _GovernmentContact('شركة النفط', '01836554', 'رقم إضافي لغرفة المتابعة', 'الخدمات الحكومية', false, 'من قائمة منشورة عام 2019؛ قد يكون قديماً', ''),
    _GovernmentContact('شركة النفط', '777545353', 'شكاوى وتظلمات', 'الخدمات الحكومية', false, 'من قائمة منشورة عام 2019؛ قد يكون قديماً', ''),
    _GovernmentContact('الهيئة العامة للطيران المدني والأرصاد', '775900004', 'شكاوى وبلاغات الابتزاز والرشوة وفق الإعلان القديم', 'الخدمات الحكومية', false, 'من قائمة منشورة عام 2019؛ قد يكون قديماً', ''),
    _GovernmentContact('دائرة التوجيه المعنوي', '176', 'رقم ورد في قائمة حكومية قديمة', 'الخدمات الحكومية', false, 'من قائمة منشورة عام 2019؛ قد يكون قديماً', ''),
  ];

  List<String> get _categories => ['الكل', ...{for (final c in _contacts) c.category}];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _call(_GovernmentContact item) async {
    if (item.number == '773000922') {
      _showMessage('هذا حساب تيليجرام منشور للتواصل وليس رقم اتصال هاتفي.');
      return;
    }
    final uri = Uri(scheme: 'tel', path: item.number);
    try {
      if (!await launchUrl(uri)) _showMessage('تعذر فتح تطبيق الاتصال على هذا الجهاز.');
    } catch (_) {
      _showMessage('تعذر فتح تطبيق الاتصال على هذا الجهاز.');
    }
  }

  Future<void> _openSource(_GovernmentContact item) async {
    if (item.sourceUrl.isEmpty) {
      _showMessage('لم يُدرج رابط رسمي لهذا الرقم بعد.');
      return;
    }
    final uri = Uri.tryParse(item.sourceUrl);
    if (uri != null) {
      try {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        _showMessage('تعذر فتح رابط المصدر.');
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final filtered = _contacts.where((c) {
      final matchesCategory = _category == 'الكل' || c.category == _category;
      final matchesQuery = query.isEmpty || ('${c.name} ${c.number} ${c.description} ${c.category}').toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('دليل أرقام الجهات الحكومية')),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(colors: [Color(0xFF302216), Color(0xFF17110C)]),
                border: Border.all(color: const Color(0xFF826235)),
              ),
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Icon(Icons.contact_phone_rounded, color: _goldLight, size: 28), SizedBox(width: 9), Text('دليل الاتصال الحكومي', style: TextStyle(color: _goldLight, fontSize: 17, fontWeight: FontWeight.w800))]),
                SizedBox(height: 8),
                Text('ابحث عن الجهة أو الرقم، واضغط على الرقم لفتح الاتصال. الأرقام غير المؤكدة موسومة بوضوح ولا ينبغي الاعتماد عليها قبل التحقق.', style: TextStyle(color: Color(0xFFD0C4B4), fontSize: 12, height: 1.7)),
              ]),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'ابحث باسم الجهة أو الرقم أو الخدمة',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.text.isEmpty ? null : IconButton(icon: const Icon(Icons.clear), onPressed: () { _search.clear(); setState(() {}); }),
                filled: true, fillColor: _panel,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: _line)),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 7),
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  return ChoiceChip(
                    label: Text(category), selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                    selectedColor: _gold, backgroundColor: _panel,
                    labelStyle: TextStyle(color: _category == category ? Colors.black : _goldLight, fontSize: 11, fontWeight: FontWeight.w700),
                    side: const BorderSide(color: _line),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Text('${filtered.length} جهة / رقم', style: const TextStyle(color: _goldLight, fontWeight: FontWeight.w800)),
              const Spacer(),
              const Icon(Icons.verified_rounded, color: _gold, size: 15),
              const SizedBox(width: 4),
              const Text('الموثق مميز بعلامة', style: TextStyle(color: Color(0xFFB7AFA2), fontSize: 10)),
            ]),
            const SizedBox(height: 9),
            if (filtered.isEmpty)
              const Padding(padding: EdgeInsets.all(24), child: Text('لا توجد نتائج مطابقة.', textAlign: TextAlign.center))
            else
              ...filtered.map((item) => _ContactCard(
                item: item,
                onCall: () => _call(item),
                onSource: () => _openSource(item),
              )),
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(color: const Color(0xFF211B14), borderRadius: BorderRadius.circular(15), border: Border.all(color: _line)),
              child: const Text('تنبيه: قد تتغير الأرقام أو تتوقف بعض الخدمات. الأرقام الموسومة «بحاجة إلى تحقق» جُمعت من قوائم أو إعلانات أقدم، ولا تمثل تأكيداً لاستمرار تشغيلها. لا تستخدم أرقام الطوارئ إلا للحالات التي تستدعيها.', style: TextStyle(color: Color(0xFFC7BDAF), fontSize: 11, height: 1.7)),
            ),
          ],
        ),
      ),
    );
  }
}

class _GovernmentContact {
  final String name, number, description, category;
  final bool verified;
  final String verification, sourceUrl;
  const _GovernmentContact(this.name, this.number, this.description, this.category, this.verified, this.verification, this.sourceUrl);
}

class _ContactCard extends StatelessWidget {
  final _GovernmentContact item;
  final VoidCallback onCall, onSource;
  const _ContactCard({required this.item, required this.onCall, required this.onSource});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(17), border: Border.all(color: _line)),
    child: Padding(
      padding: const EdgeInsets.all(13),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.account_balance_rounded, color: _gold, size: 23),
          const SizedBox(width: 9),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.name, style: const TextStyle(color: _goldLight, fontWeight: FontWeight.w800, fontSize: 13)),
            const SizedBox(height: 4),
            Text(item.description, style: const TextStyle(color: Color(0xFFC7BDAF), fontSize: 11.5, height: 1.55)),
          ])),
          if (item.verified) const Icon(Icons.verified_rounded, color: _gold, size: 18),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: SelectableText(item.number, textDirection: TextDirection.ltr, style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: .5))),
          IconButton(onPressed: onCall, tooltip: 'اتصال', icon: const Icon(Icons.call_rounded, color: _goldLight)),
          IconButton(onPressed: onSource, tooltip: 'مصدر الرقم', icon: const Icon(Icons.open_in_new_rounded, color: _gold)),
        ]),
        Text(item.verification, style: TextStyle(color: item.verified ? _goldLight : const Color(0xFFD0B18A), fontSize: 10.5, height: 1.5)),
      ]),
    ),
  );
}
