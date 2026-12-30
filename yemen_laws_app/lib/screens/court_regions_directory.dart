import 'package:flutter/material.dart';

const _gold = Color(0xFFD4AF6A);
const _goldLight = Color(0xFFF1D9A0);
const _panel = Color(0xFF171310);
const _line = Color(0xFF51412D);

class AmanatCourtsDirectoryScreen extends StatefulWidget {
  const AmanatCourtsDirectoryScreen({super.key});
  @override
  State<AmanatCourtsDirectoryScreen> createState() => _AmanatCourtsDirectoryScreenState();
}

class _AmanatCourtsDirectoryScreenState extends State<AmanatCourtsDirectoryScreen> {
  String _selected = 'صنعاء القديمة';
  String _query = '';
  bool _searchByCourt = false;
  @override
  Widget build(BuildContext context) {
    final item = _areas.firstWhere((e) => e.name == _selected);
    final matches = item.neighborhoods.where((v) => v.contains(_query.trim())).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('دليل محاكم أمانة العاصمة')),
      body: Directionality(textDirection: TextDirection.rtl, child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _hero(),
          const SizedBox(height: 14),
          _panelCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('ابحث في الاختصاص المكاني', style: TextStyle(color: _goldLight, fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              ChoiceChip(
                label: const Text('البحث عن منطقة / حي'),
                selected: !_searchByCourt,
                onSelected: (_) => setState(() { _searchByCourt = false; _query = ''; }),
              ),
              ChoiceChip(
                label: const Text('البحث عن محكمة'),
                selected: _searchByCourt,
                onSelected: (_) => setState(() { _searchByCourt = true; _query = ''; }),
              ),
            ]),
            const SizedBox(height: 10),
            TextField(
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: _searchByCourt ? 'اكتب اسم المحكمة...' : 'اكتب اسم المنطقة أو الحي أو الحارة...',
                border: const OutlineInputBorder(),
              ),
            ),
            if (_query.isNotEmpty) ...[
              const SizedBox(height: 10),
              ..._areas.where((area) {
                final q = _query.toLowerCase();
                if (_searchByCourt) return area.court.toLowerCase().contains(q);
                return area.name.toLowerCase().contains(q) ||
                    area.neighborhoods.any((n) => n.toLowerCase().contains(q));
              }).map((area) => Card(
                color: const Color(0xFF282016),
                child: ListTile(
                  title: Text(_searchByCourt ? area.court : area.name,
                    style: const TextStyle(color: _goldLight, fontWeight: FontWeight.w800)),
                  subtitle: Text(
                    _searchByCourt
                      ? 'المناطق التابعة: ${area.name}'
                      : 'المحكمة المختصة: ${area.court}',
                    style: const TextStyle(color: Color(0xFFE5DDD0)),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, color: _gold, size: 16),
                  onTap: () => setState(() { _selected = area.name; _query = ''; }),
                ),
              )),
              if (!_areas.any((area) {
                final q = _query.toLowerCase();
                return _searchByCourt
                  ? area.court.toLowerCase().contains(q)
                  : area.name.toLowerCase().contains(q) || area.neighborhoods.any((n) => n.toLowerCase().contains(q));
              }))
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('لا توجد نتيجة مطابقة في البيانات المدخلة.', style: TextStyle(color: Color(0xFFC7BDAF))),
                ),
            ],
            const Divider(color: _line, height: 22),
            const Text('أو اختر المنطقة لعرض تفاصيل اختصاصها:', style: TextStyle(color: Color(0xFFE5DDD0), fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selected, isExpanded: true,
              items: _areas.map((e) => DropdownMenuItem(value: e.name, child: Text(e.name))).toList(),
              onChanged: (v) => setState(() { _selected = v ?? _selected; _query = ''; }),
              decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
            ),
          ])),
          const SizedBox(height: 12),
          _panelCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('المحكمة المختصة بحسب المنطقة', style: TextStyle(color: _goldLight, fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 8),
            Text(item.court, style: const TextStyle(color: _gold, fontWeight: FontWeight.w900, fontSize: 19)),
            const SizedBox(height: 7),
            Text(item.status, style: const TextStyle(color: Color(0xFFE5DDD0), height: 1.7)),
            if (item.special.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(item.special, style: const TextStyle(color: _goldLight, height: 1.7)),
            ],
          ])),
          const SizedBox(height: 12),
          _panelCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('الأحياء والحارات الواردة في البيانات', style: TextStyle(color: _goldLight, fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 8),
            if (item.neighborhoods.isEmpty)
              const Text('لم ترد في البيانات الحالية قائمة تفصيلية بأحياء وحارات هذه المنطقة. يلزم إرفاق كشف رسمي تفصيلي قبل عرض أسماء غير موثقة.', style: TextStyle(color: Color(0xFFC7BDAF), height: 1.8))
            else if (matches.isEmpty)
              const Text('لا توجد نتيجة مطابقة في القائمة المدخلة.', style: TextStyle(color: Color(0xFFC7BDAF)))
            else
              Wrap(spacing: 7, runSpacing: 7, children: matches.map((v) => Chip(
                label: Text(v, style: const TextStyle(color: _goldLight, fontSize: 11)),
                backgroundColor: const Color(0xFF302216), side: const BorderSide(color: _line),
              )).toList()),
            const SizedBox(height: 7),
            Text('عدد الأسماء المدرجة: ${item.neighborhoods.length}', style: const TextStyle(color: _gold, fontSize: 11)),
          ])),
          const SizedBox(height: 12),
          _panelCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('الحدود الإدارية للمنطقة', style: TextStyle(color: _goldLight, fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 8),
            Text(item.boundaries, style: const TextStyle(color: Color(0xFFE5DDD0), height: 1.9, fontSize: 12.5)),
          ])),
          const SizedBox(height: 12),
          _panelCard(const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('المصدر والتنبيه القانوني', style: TextStyle(color: _goldLight, fontWeight: FontWeight.w800)),
            SizedBox(height: 7),
            Text('الحدود والأحياء المعروضة هنا نُقلت من البيانات الوصفية المقدمة عن التقسيم الإداري لأمانة العاصمة وفق القرار الجمهوري رقم (3) لسنة 2001م، ولم تُعامل تلقائياً على أنها نص قرار الاختصاص القضائي.', style: TextStyle(color: Color(0xFFC7BDAF), height: 1.8, fontSize: 11.5)),
            SizedBox(height: 7),
            Text('قرار رئيس مجلس القضاء الأعلى رقم (91) لسنة 1446هـ هو المرجع القضائي لإنشاء المحاكم الجديدة وتغيير مسميات المحاكم القائمة وتحديد اختصاصاتها. ويجب مراجعة نص القرار ومرفقاته وأي قرارات لاحقة قبل الاعتماد في صحيفة الدعوى. كما أن الاسم الإداري للمنطقة لا يحسم الاختصاص النوعي أو أي اختصاص خاص.', style: TextStyle(color: Color(0xFFC7BDAF), height: 1.8, fontSize: 11.5)),
          ])),
        ],
      )),
    );
  }

  Widget _hero() => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(21),
      gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF302216), Color(0xFF17110C)]),
      border: Border.all(color: const Color(0xFF826235)),
    ),
    child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(Icons.account_balance_rounded, color: _gold), SizedBox(width: 8), Text('دليل قضائي محلي', style: TextStyle(color: _gold, fontWeight: FontWeight.w800))]),
      SizedBox(height: 10),
      Text('محاكم أمانة العاصمة وحدود مناطقها', style: TextStyle(color: _goldLight, fontSize: 19, fontWeight: FontWeight.w900)),
      SizedBox(height: 7),
      Text('ابحث باسم المنطقة أو الحي لمعرفة المحكمة المختصة، أو ابحث باسم المحكمة لمعرفة المناطق التابعة لها، ثم افتح النتيجة لعرض التفاصيل والحدود.', style: TextStyle(color: Color(0xFFD0C4B4), height: 1.7, fontSize: 12)),
    ]),
  );

  Widget _panelCard(Widget child) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: _line)),
    child: child,
  );
}

class _CourtArea {
  final String name, court, status, special, boundaries;
  final List<String> neighborhoods;
  const _CourtArea(this.name, this.court, this.status, this.neighborhoods, this.boundaries, {this.special = ''});
}

const List<_CourtArea> _areas = [
  _CourtArea('صنعاء القديمة', 'محكمة صنعاء القديمة الابتدائية', 'المنطقة الإدارية: صنعاء القديمة. المحكمة منشأة ضمن المحاكم الجديدة المشار إليها في قرار مجلس القضاء الأعلى رقم (91) لسنة 1446هـ.', ['حي صنعاء القديمة'], 'شمالاً: شارع شعوب ابتداءً من جولة القيادة مروراً بشارع المشهد حتى تقاطعه مع شارع مسيك. شرقاً: شارع مسيك ابتداءً من تقاطعه مع شارع المشهد حتى جولة باب السلام. جنوباً: شارع باب السلام مروراً بشارع الزبيري حتى جسر الصداقة. غرباً: شارع علي عبد المغني من جسر الصداقة حتى تقاطعه مع شارع شعوب عند جولة القيادة.'),
  _CourtArea('آزال', 'محكمة آزال الابتدائية', 'المنطقة الإدارية: آزال. وهو الاسم الحالي لمحكمة شرق أمانة العاصمة الابتدائية وفق ما أورده إعلان وزارة العدل عن قرار مجلس القضاء الأعلى رقم (91) لسنة 1446هـ.', ['ماجل الأمير','غول المراني','زلعاط','جامع الفوز','جامع الصادق','ظهر حمير الجنوبية','ظهر حمير الشمالية','المشهد','بستان عمر','مسيك الشرقية','عمر بن الخطاب','عمار بن ياسر','سد نقم','وادي القصر','غزل الباش','عين الفقيه','غول البلس','التعاون','لكمة الزبيد','السلم'], 'شمالاً: شارع نشوان الحميري حتى جولة الشهيد، ثم غرباً عبر الشارع الواصل بين جولة المشهد وشارع زايد والمار شمال السوق، ثم جنوباً عبر شارع زايد حتى باب شعوب، ثم شرقاً عبر شارع المشهد فشارع مسيك حتى تقاطعه مع شارع (10) شمال الخزان، ثم عبره حتى شارع سائلة غول البلس، وغرباً حتى شارع خولان ثم إلى شارع (20) متراً. ويستكمل الحد من شارع نشوان الحميري حتى جولة الشهيد ونهاية الحدود الإدارية الشرقية للأمانة. شرقاً: نهاية الحدود الإدارية للأمانة عند جبل براش. جنوباً: حدود منطقتي صنعاء القديمة وآزال. غرباً: حدود منطقة الثورة.', special: 'يلزم مطابقة مسار الحد الشمالي مع الخريطة الرسمية؛ ورد في النص الوصفي المقدم تكرار/التباس في نقطة بداية شارع نشوان الحميري.'),
  _CourtArea('الصافية', 'محكمة الصافية الابتدائية', 'المنطقة الإدارية: الصافية. المحكمة من المحاكم الابتدائية الست التي أعلن عن إنشائها في قرار مجلس القضاء الأعلى رقم (91) لسنة 1446هـ.', ['جامع الروض','مستشفى الثورة العام','مدرسة الشعب الصناعية','النور','مدرسة ابن خلدون','المجد','سبأ','معاذ بن جبل','الصعدي','الفتح الشمالية','التضامن','الفتح الوسطى','الفتح الجنوبية','المخرصات'], 'شمالاً: شارع الزبيري من تقاطعه مع السائلة وعبر شارع السلام وامتداده عبر شارع مسيك حتى تقاطعه مع شارع (10) شمال الخزان. شرقاً: حدود منطقة آزال ونهاية الحدود الإدارية للأمانة عند جبل براش. جنوباً: الخط الدائري الجنوبي من تقاطعه مع الشارع المار شرق المالية حتى جولة تعز، ثم شارع تعز حتى شارع (45)، وعبره حتى نهاية الحدود الإدارية الشرقية للأمانة. غرباً: السائلة من تقاطعها مع شارع الزبيري وعبر شارع سلاح المهندسين حتى شارع التضامن، ثم غرباً عبر شارع التضامن حتى الشارع المار شرق وزارة المالية، ومنه إلى الدائري الجنوبي.'),
  _CourtArea('السبعين', 'محكمة السبعين الابتدائية', 'المنطقة الإدارية: السبعين. وهو الاسم الحالي لمحكمة جنوب غرب أمانة العاصمة الابتدائية وفق قرار مجلس القضاء الأعلى رقم (91) لسنة 1446هـ.', ['الحورش','حديقة 36 سبتمبر','الحمزة','دار الرعاية الاجتماعية','جامع النور','ظفار','بئر عبيد','الحسين بن علي','فج عطان','برك بن حجاج','مدرسة آزال','الشهداء الشمالية','الشهداء الجنوبية','مدينة حدة السكنية','ميدان السبعين','مستشفى السبعين','النصر','الأشتر','جرب الذهب','بيت معياد','الصهيب','القادسية الجنوبية','القادسية الشرقية','القادسية الغربية','مدينة الأصبحي'], 'شمالاً: شارع الخط الدائري الجنوبي من تقاطعه مع شارع أبو الحسن الهمداني (شارع حدة) حتى شارع تعز، ثم جنوباً عبر شارع تعز حتى شارع (45)، وشرقاً عبر شارع (45) حتى نهاية الحدود الإدارية للأمانة. شرقاً: نهاية الحدود الإدارية للأمانة. غرباً: شارع أبو الحسن الهمداني من الدائري الجنوبي حتى شارع (60)، ثم غرباً عبر شارع (60) حتى الأكمة شرق منتزه عطان، والامتداد جنوب غرب حتى نهاية الحدود الجنوبية الغربية للأمانة.'),
  _CourtArea('الوحدة', 'محكمة الوحدة الابتدائية', 'المنطقة الإدارية: الوحدة. المحكمة من المحاكم الابتدائية الست التي أعلن عن إنشائها في قرار مجلس القضاء الأعلى رقم (91) لسنة 1446هـ.', ['مدرسة أروى','البليلي','بئر بشير','بئر نهشل','بئر أبوزينة','خالد بن الوليد','جامع الخير','الصافية الوسطى','المديرية','مدرسة بغداد','الكظيمة','مصعب بن عمير','أبو عبيدة بن الجراح','الفدايد','وادي محمود','المدرسة الفنية','القحطمي','جامع حجر'], 'شمالاً: شارع الزبيري من تقاطعه مع السائلة حتى نهاية الحدود الإدارية الغربية للأمانة. شرقاً: حدود منطقتي الصافية والسبعين. جنوباً: حدود منطقة السبعين. غرباً: الحدود الإدارية الغربية للأمانة.'),
  _CourtArea('التحرير', 'محكمة التحرير الابتدائية', 'المنطقة الإدارية: التحرير. المحكمة من المحاكم الابتدائية الست التي أعلن عن إنشائها في قرار مجلس القضاء الأعلى رقم (91) لسنة 1446هـ.', ['الجامعة القديمة','قاع العلفي','بئر البهمة','باب البلقة','الكهرباء','الغروس','باب الروم','بئر السويدي','بستان الخير','الشراعي','البونية','الصياد','بستان التصور','الإذاعة','مستشفى الكويت'], 'شمالاً: شارع محمد بن إسماعيل الأمير من جولة القيادة حتى شارع الزراعة. شرقاً: حدود منطقة صنعاء القديمة. جنوباً: شارع الزبيري من جسر الصداقة حتى الخط الدائري الغربي. غرباً: الخط الدائري الغربي من شارع الزبيري حتى شارع (20)، ثم شرقاً حتى شارع الزراعة، وعبره حتى شارع ابن الأمير.'),
  _CourtArea('معين', 'محكمة معين الابتدائية', 'المنطقة الإدارية: معين. وهو الاسم الحالي لمحكمة غرب أمانة العاصمة الابتدائية وفق قرار مجلس القضاء الأعلى رقم (91) لسنة 1446هـ.', ['معين الغربية','التيسير','صلاح الدين الأيوبي','مدينة الأنسي السكنية','سعد بن أبي وقاص','علي بن أبي طالب','جامع قلالة','اليرموك','ماجل السميع','عبدالرحمن الغافقي','كلية الطب','لكمة مذبح','الخير والسلام','كلية الطيران نور غدر','الشوكاني','بستان اليمنتي','بستان ناصر','الغدير الشرقية','الغدير الغربية','معين الشرقية','بئر السري','بئر الرقاص','جامع القليسي'], 'شمالاً: شارع المدرعات من تقاطعه مع شارع القاهرة (الخط الدائري الشمالي)، ثم شمالاً عبر شارع (60) حتى شارع (20)، وعبره حتى طريق وادي ظهر. شرقاً: حدود منطقتي التحرير والثورة. جنوباً: حدود منطقتي التحرير والسبعين. غرباً: نهاية الحدود الإدارية للأمانة.'),
  _CourtArea('الثورة', 'محكمة الثورة الابتدائية', 'المنطقة الإدارية: الثورة. وهو الاسم الحالي لمحكمة شمال أمانة العاصمة الابتدائية وفق قرار مجلس القضاء الأعلى رقم (91) لسنة 1446هـ.', ['مدينة الثورة الرياضية','عبد القيوم','الجراف','جامع ربعين','خزائن مطهر','بئر البلس','الشهيد الكيسي','المشهد','حديقة الثورة','وادي المعقر','الحصبة الشمالية','سنتر الشمس','بئر العصيمي','مستشفى الأطراف','مشروع مياه صنعاء','اللجنة الدائمة','سواد حنش','المذلل بالغمامة','بئر التركي','بئر الزرقاء','مدرسة سبأ','بلقيس','بئر الدار','بئر أبو شملة','بئر الصباغ','بئر الشايف','وادي فاطمة','جامع عزب'], 'شمالاً: شارع الستين الشمالي من تقاطعه مع طريق صعدة حتى تقاطعه مع طريق صعدة (وفق الصياغة الواردة في البيانات المقدمة، وتحتاج مراجعة للخريطة). شرقاً: شارع القيادة من جولة القيادة عبر شارع الميثاق حتى شارع الجامعة العربية، ثم شرقاً حتى شارع الجمهورية، وشمالاً عبره وعبر شارع المطار حتى شارع (60). جنوباً: حدود منطقتي التحرير ومعين. غرباً: شارع (60) الغربي من طريق وادي ظهر (جولة مذبح) حتى طريق صعدة.'),
  _CourtArea('شعوب', 'محكمة شعوب الابتدائية', 'المنطقة الإدارية: شعوب. المحكمة من المحاكم الابتدائية الست التي أعلن عن إنشائها في قرار مجلس القضاء الأعلى رقم (91) لسنة 1446هـ.', ['فروة','المستشفى العسكري','بئر السنيدار','بئر الدفعي','بئر الوشاح','الخرايق','بئر القحوم','مدرسة الفاروق','قبة جباري','بئر القشم','المحاريق','السياح','مسيك الوسطى','مسيك المزرعة','الحشيشية','بئر زيد','بئر عرهب','سد شعوب','سد مأرب','الحافة','جامع الرضوان','بئر التياني','وادي جميل','هبرة','جامع الفرقان','سيف بن ذي يزن','مدينة سعوان الحضرية','مدينة البنك اليمني','عمر المختار'], 'شمالاً: شارع (60) الشمالي من تقاطعه مع شارع المطار شرقاً حتى شارع مأرب، ثم عبر شارع مأرب حتى نهاية الحدود الشمالية للأمانة. شرقاً: نهاية الحدود الإدارية للأمانة عند جبل الرون. جنوباً: حدود منطقتي صنعاء القديمة وآزال. غرباً: حدود منطقة الثورة.'),
  _CourtArea('بني الحارث', 'محكمة شرق بني الحارث الابتدائية ومحكمة غرب بني الحارث الابتدائية', 'المنطقة الإدارية: بني الحارث. قرار مجلس القضاء الأعلى رقم (91) لسنة 1446هـ عدّل مسمى محكمة بني الحارث إلى محكمة شرق بني الحارث، وأنشأ محكمة غرب بني الحارث.', [], 'لم يرد في البيانات المقدمة وصف الحدود التفصيلية لمديرية بني الحارث ولا قوائم أحيائها وحاراتها. لا يصح استنتاجها من الوصف العام وحده.', special: 'يفصل بين نطاق محكمة شرق بني الحارث ومحكمة غرب بني الحارث شارع عمران. يلزم إدخال الأحياء الواقعة شرق الشارع وغربه من الملحق/الخريطة الرسمية للقرار رقم (91) لسنة 1446هـ.'),
];
