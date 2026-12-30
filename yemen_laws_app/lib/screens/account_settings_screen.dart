import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../data/db_helper.dart';
import '../providers/settings_provider.dart';
import 'package:provider/provider.dart';
import 'feedback/feedback_screen.dart';
import 'favorites/favorites_screen.dart';
import 'account_tools_screen.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  bool _loading = true;
  int _lawCount = 0;
  int _articleCount = 0;
  int _favoriteCount = 0;
  int _noteCount = 0;

  static const _privacyUrl =
      'https://github.com/ghgfcrcgrf57566-beep/Encyclopedia-of-Yemeni-Law/blob/main/privacy-policy.html';

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final db = await DBHelper.instance.database;
      final laws = await db.rawQuery('SELECT COUNT(*) AS n FROM laws');
      final articles = await db.rawQuery('SELECT COUNT(*) AS n FROM mawad');
      final favorites = await db.rawQuery('SELECT COUNT(*) AS n FROM favorites');
      final notes = await db.rawQuery('SELECT COUNT(*) AS n FROM article_notes');
      if (!mounted) return;
      setState(() {
        _lawCount = (laws.first['n'] as num?)?.toInt() ?? 0;
        _articleCount = (articles.first['n'] as num?)?.toInt() ?? 0;
        _favoriteCount = (favorites.first['n'] as num?)?.toInt() ?? 0;
        _noteCount = (notes.first['n'] as num?)?.toInt() ?? 0;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showGoogleSignInInfo() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تسجيل الدخول بحساب Google', textAlign: TextAlign.right),
        content: const Text(
          'ميزة تسجيل الدخول لم تُفعّل بعد. يلزم أولاً إنشاء مشروع Firebase وربطه بمعرّف تطبيق الموسوعة وإعداد ملفات التهيئة الرسمية. ستظل القوانين والكتب متاحة محلياً دون تسجيل الدخول.',
          textAlign: TextAlign.right,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  Future<void> _shareApp() async {
    await SharePlus.instance.share(
      ShareParams(
        text: 'موسوعة القانون اليمني\nمرجعك القانوني اليمني في تطبيق واحد.',
      ),
    );
  }

  void _comingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('هذه الخانة أُضيفت، وسيتم تفعيل وظيفتها في مرحلة التطوير التالية.')),
    );
  }

  Future<void> _openPrivacy() async {
    final uri = Uri.parse(_privacyUrl);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر فتح سياسة الخصوصية حالياً.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.accent;
    final settings = context.watch<SettingsProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('حسابي والإعدادات')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: context.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: context.divider),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: accent.withValues(alpha: .16),
                  child: Icon(Icons.person_outline_rounded, size: 34, color: accent),
                ),
                const SizedBox(height: 10),
                Text(
                  'مرحباً بك في موسوعة القانون اليمني',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.textPrimary, fontWeight: FontWeight.w800, fontSize: 16),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _showGoogleSignInInfo,
                    icon: const Icon(Icons.account_circle_outlined),
                    label: const Text('تسجيل الدخول بحساب Google'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _SectionTitle(title: 'إحصائيات الموسوعة', icon: Icons.insights_rounded),
          const SizedBox(height: 10),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.8,
              children: [
                _StatTile(label: 'القوانين', value: _lawCount, icon: Icons.account_balance_outlined),
                _StatTile(label: 'المواد القانونية', value: _articleCount, icon: Icons.article_outlined),
                _StatTile(label: 'المواد المفضلة', value: _favoriteCount, icon: Icons.bookmark_outline_rounded),
                _StatTile(label: 'الملاحظات', value: _noteCount, icon: Icons.sticky_note_2_outlined),
              ],
            ),
          const SizedBox(height: 20),
          _SectionTitle(title: 'تخصيص واجهة التطبيق', icon: Icons.palette_outlined),
          const SizedBox(height: 8),
          _SettingsPanel(children: [
            SwitchListTile(
              secondary: Icon(Icons.dark_mode_outlined, color: accent),
              title: const Text('الوضع الليلي'),
              subtitle: const Text('إيقافه يفعّل المظهر النهاري.'),
              value: settings.themeMode == ThemeMode.dark,
              onChanged: (enabled) => settings.setThemeMode(enabled ? ThemeMode.dark : ThemeMode.light),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(Icons.text_fields_rounded, color: accent),
              title: const Text('حجم خط المواد القانونية'),
              subtitle: Text('الحجم الحالي: ${(settings.fontScale * 100).round()}٪'),
              trailing: Wrap(
                spacing: 2,
                children: [
                  IconButton(
                    tooltip: 'تصغير الخط',
                    onPressed: settings.fontScale > SettingsProvider.minFontScale ? settings.decreaseFontScale : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  IconButton(
                    tooltip: 'تكبير الخط',
                    onPressed: settings.fontScale < SettingsProvider.maxFontScale ? settings.increaseFontScale : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                  IconButton(
                    tooltip: 'إعادة ضبط الخط',
                    onPressed: settings.resetFontScale,
                    icon: const Icon(Icons.restart_alt_rounded),
                  ),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 20),
          _SectionTitle(title: 'إعدادات القراءة', icon: Icons.menu_book_rounded),
          const SizedBox(height: 8),
          _SettingsPanel(children: [
            _ActionTile(
              icon: Icons.format_line_spacing_rounded,
              title: 'تباعد الأسطر وتنسيق النص',
              subtitle: 'خيارات إضافية لتسهيل قراءة النصوص القانونية',
              onTap: _comingSoon,
            ),
            const Divider(height: 1),
            _ActionTile(
              icon: Icons.font_download_outlined,
              title: 'نوع الخط',
              onTap: _comingSoon,
            ),
            const Divider(height: 1),
            _ActionTile(
              icon: Icons.color_lens_outlined,
              title: 'ألوان خلفية القراءة',
              onTap: _comingSoon,
            ),
          ]),
          const SizedBox(height: 20),
          _SectionTitle(title: 'مكتبتي القانونية', icon: Icons.local_library_outlined),
          const SizedBox(height: 8),
          _SettingsPanel(children: [
            _ActionTile(
              icon: Icons.bookmark_outline_rounded,
              title: 'المواد المحفوظة والمفضلة',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FavoritesScreen())),
            ),
            const Divider(height: 1),
            _ActionTile(
              icon: Icons.collections_bookmark_outlined,
              title: 'مكتبتي الخاصة',
              subtitle: 'تجميع المواد المفضلة في قسم المكتبة',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FavoritesScreen())),
            ),
            const Divider(height: 1),
            _ActionTile(
              icon: Icons.sticky_note_2_outlined,
              title: 'ملاحظاتي القانونية',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LegalNotesScreen())),
            ),
          ]),
          const SizedBox(height: 20),
          _SectionTitle(title: 'التحديثات والتنبيهات', icon: Icons.notifications_active_outlined),
          const SizedBox(height: 8),
          _SettingsPanel(children: [
            _ActionTile(
              icon: Icons.notifications_outlined,
              title: 'إعدادات التنبيهات والإشعارات',
              subtitle: 'تنبيهات القوانين والمراجع والتحديثات الجديدة',
              onTap: _comingSoon,
            ),
            const Divider(height: 1),
            _ActionTile(
              icon: Icons.new_releases_outlined,
              title: 'آخر القوانين والمراجع المضافة',
              onTap: _comingSoon,
            ),
            const Divider(height: 1),
            _ActionTile(
              icon: Icons.history_edu_outlined,
              title: 'سجل تحديثات التشريعات',
              onTap: _comingSoon,
            ),
          ]),
          const SizedBox(height: 20),
          _SectionTitle(title: 'صيانة الموسوعة', icon: Icons.build_circle_outlined),
          const SizedBox(height: 8),
          _SettingsPanel(children: [
            _ActionTile(
              icon: Icons.storage_outlined,
              title: 'إدارة مساحة التخزين',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StorageInfoScreen())),
            ),
            const Divider(height: 1),
            _ActionTile(
              icon: Icons.fact_check_outlined,
              title: 'فحص سلامة قواعد البيانات',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DatabaseHealthScreen())),
            ),
          ]),
          const SizedBox(height: 20),
          _SectionTitle(title: 'التواصل والمعلومات', icon: Icons.info_outline_rounded),
          const SizedBox(height: 8),
          _SettingsPanel(children: [
            _ActionTile(
              icon: Icons.support_agent_rounded,
              title: 'الدعم الفني والملاحظات',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FeedbackScreen())),
            ),
            const Divider(height: 1),
            _ActionTile(
              icon: Icons.share_outlined,
              title: 'مشاركة التطبيق',
              onTap: _shareApp,
            ),
            const Divider(height: 1),
            _ActionTile(
              icon: Icons.privacy_tip_outlined,
              title: 'سياسة الاستخدام والخصوصية',
              onTap: _openPrivacy,
            ),
            const Divider(height: 1),
            _ActionTile(
              icon: Icons.info_outline_rounded,
              title: 'عن موسوعة القانون اليمني',
              subtitle: 'الإصدار 1.0.2',
              onTap: () => showAboutDialog(
                context: context,
                applicationName: AppConstants.appNameAr,
                applicationVersion: '1.0.2',
                applicationLegalese: AppConstants.copyrightText,
              ),
            ),
          ]),
          const SizedBox(height: 16),
          Text(
            'تعمل القوانين والمكتبة المحلية دون الحاجة إلى تسجيل الدخول أو الاتصال بالإنترنت.',
            textAlign: TextAlign.center,
            style: TextStyle(color: context.textSecondary, fontSize: 12, height: 1.6),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, color: context.accent, size: 21),
          const SizedBox(width: 8),
          Text(title, style: TextStyle(color: context.textPrimary, fontWeight: FontWeight.w800, fontSize: 15)),
        ],
      );
}

class _SettingsPanel extends StatelessWidget {
  final List<Widget> children;
  const _SettingsPanel({required this.children});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.divider),
        ),
        child: Column(children: children),
      );
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  const _ActionTile({required this.icon, required this.title, this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        leading: Icon(icon, color: context.accent),
        title: Text(title, textAlign: TextAlign.right),
        subtitle: subtitle == null ? null : Text(subtitle!, textAlign: TextAlign.right),
        trailing: const Icon(Icons.chevron_left_rounded),
      );
}

class _StatTile extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  const _StatTile({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.divider),
        ),
        child: Row(
          children: [
            Icon(icon, color: context.accent, size: 24),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('$value', style: TextStyle(color: context.textPrimary, fontWeight: FontWeight.w900, fontSize: 19)),
                  Text(label, textAlign: TextAlign.right, style: TextStyle(color: context.textSecondary, fontSize: 11.5)),
                ],
              ),
            ),
          ],
        ),
      );
}
