import 'dart:io';

import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../data/db_helper.dart';
import '../data/repositories/laws_repository.dart';
import 'article/article_detail_screen.dart';

class LegalNotesScreen extends StatefulWidget {
  const LegalNotesScreen({super.key});

  @override
  State<LegalNotesScreen> createState() => _LegalNotesScreenState();
}

class _LegalNotesScreenState extends State<LegalNotesScreen> {
  List<Map<String, Object?>> _notes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = await DBHelper.instance.database;
    final rows = await db.rawQuery('''
      SELECT n.mada_id, n.note_text, n.updated_at, m.number, l.name AS law_name
      FROM article_notes n
      JOIN mawad m ON m.id=n.mada_id
      JOIN laws l ON l.id=m.law_id
      ORDER BY n.updated_at DESC
    ''');
    if (!mounted) return;
    setState(() { _notes = rows; _loading = false; });
  }

  Future<void> _edit(Map<String, Object?> row) async {
    final controller = TextEditingController(text: row['note_text'] as String? ?? '');
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('ملاحظتك على المادة (${row['number']})'),
        content: TextField(controller: controller, maxLines: 6, textAlign: TextAlign.right, decoration: const InputDecoration(hintText: 'اكتب ملاحظتك القانونية...')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text), child: const Text('حفظ')),
        ],
      ),
    );
    controller.dispose();
    if (value == null) return;
    await LawsRepository.instance.saveArticleNote(row['mada_id'] as int, value);
    await _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ملاحظاتي القانونية')),
    body: _loading
      ? const Center(child: CircularProgressIndicator())
      : _notes.isEmpty
        ? Center(child: Text('لا توجد ملاحظات محفوظة على المواد بعد.', style: TextStyle(color: context.textSecondary)))
        : ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: _notes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (ctx, i) {
              final row = _notes[i];
              return Card(child: ListTile(
                title: Text('مادة (${row['number']}) — ${row['law_name']}', textAlign: TextAlign.right),
                subtitle: Text(row['note_text'] as String? ?? '', textAlign: TextAlign.right, maxLines: 3, overflow: TextOverflow.ellipsis),
                onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => ArticleDetailScreen(maddaId: row['mada_id'] as int))),
                trailing: IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _edit(row)),
              ));
            },
          ),
  );
}

class DatabaseHealthScreen extends StatefulWidget {
  const DatabaseHealthScreen({super.key});

  @override
  State<DatabaseHealthScreen> createState() => _DatabaseHealthScreenState();
}

class _DatabaseHealthScreenState extends State<DatabaseHealthScreen> {
  bool _checking = false;
  String? _result;

  Future<void> _check() async {
    setState(() { _checking = true; _result = null; });
    try {
      final db = await DBHelper.instance.database;
      final rows = await db.rawQuery('PRAGMA integrity_check');
      final integrity = rows.isNotEmpty ? rows.first.values.first.toString() : 'لم تُرجع قاعدة البيانات نتيجة';
      final laws = await db.rawQuery('SELECT COUNT(*) AS n FROM laws');
      final articles = await db.rawQuery('SELECT COUNT(*) AS n FROM mawad');
      final favorites = await db.rawQuery('SELECT COUNT(*) AS n FROM favorites');
      final notes = await db.rawQuery('SELECT COUNT(*) AS n FROM article_notes');
      if (!mounted) return;
      setState(() {
        _result = 'نتيجة الفحص: $integrity\nعدد القوانين: ${laws.first['n']}\nعدد المواد: ${articles.first['n']}\nالمفضلة: ${favorites.first['n']}\nالملاحظات: ${notes.first['n']}';
      });
    } catch (e) {
      if (mounted) setState(() => _result = 'تعذر إكمال الفحص: $e');
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('فحص سلامة قاعدة البيانات')),
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('يجري الفحص محلياً على قاعدة بيانات الموسوعة. لا يتم إرسال أي بيانات إلى خادم خارجي.', textAlign: TextAlign.right, style: TextStyle(color: context.textSecondary, height: 1.6)),
        const SizedBox(height: 18),
        FilledButton.icon(onPressed: _checking ? null : _check, icon: const Icon(Icons.fact_check_outlined), label: Text(_checking ? 'جارٍ الفحص...' : 'بدء الفحص')),
        if (_checking) const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator())),
        if (_result != null) Card(child: Padding(padding: const EdgeInsets.all(16), child: SelectableText(_result!, textAlign: TextAlign.right, style: TextStyle(color: context.textPrimary, height: 1.8)))),
      ]),
    ),
  );
}

class StorageInfoScreen extends StatefulWidget {
  const StorageInfoScreen({super.key});

  @override
  State<StorageInfoScreen> createState() => _StorageInfoScreenState();
}

class _StorageInfoScreenState extends State<StorageInfoScreen> {
  int? _bytes;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final db = await DBHelper.instance.database;
      final file = File(db.path);
      final size = await file.length();
      if (mounted) setState(() => _bytes = size);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  String _format(int bytes) {
    if (bytes >= 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    if (bytes >= 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '$bytes بايت';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('إدارة مساحة التخزين')),
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Icon(Icons.storage_rounded, size: 52),
        const SizedBox(height: 12),
        Text('حجم قاعدة البيانات المحلية', textAlign: TextAlign.center, style: TextStyle(color: context.textPrimary, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(_bytes == null ? (_error ?? 'جارٍ حساب الحجم...') : _format(_bytes!), textAlign: TextAlign.center, style: TextStyle(color: context.accent, fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        Text('تعرض هذه الصفحة حجم ملف قاعدة البيانات فقط. لا يوجد حذف تلقائي أو مسح لبياناتك من هنا.', textAlign: TextAlign.right, style: TextStyle(color: context.textSecondary, height: 1.7)),
      ]),
    ),
  );
}
