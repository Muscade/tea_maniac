import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/l10n/locale_provider.dart';
import '../../core/router/router.dart';
import '../../features/auth/auth_providers.dart';
import '../collection/collection_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _publicCatalogue = false;
  bool _loadingCatalogue = true;

  @override
  void initState() {
    super.initState();
    _loadGlobalSettings();
  }

  Future<void> _loadGlobalSettings() async {
    final doc = await FirebaseFirestore.instance.doc('settings/global').get();
    if (mounted) {
      setState(() {
        _publicCatalogue =
            (doc.data()?['publicCatalogueEnabled'] as bool?) ?? false;
        _loadingCatalogue = false;
      });
    }
  }

  Future<void> _togglePublicCatalogue(bool value) async {
    setState(() => _publicCatalogue = value);
    await FirebaseFirestore.instance
        .doc('settings/global')
        .set({'publicCatalogueEnabled': value}, SetOptions(merge: true));
  }

  Future<void> _exportJson() async {
    final teas = await ref.read(teaBagServiceProvider).getCollection().first;
    final data = teas.map((t) => t.toJson()).toList();
    final json = const JsonEncoder.withIndent('  ').convert(data);
    await SharePlus.instance.share(
      ShareParams(
        text: json,
        subject: 'tea_collection.json',
      ),
    );
  }

  Future<void> _exportCsv() async {
    final teas = await ref.read(teaBagServiceProvider).getCollection().first;
    final header = 'brand,name,type,country,tags,quantity,packaging,taste';
    final rows = teas.map((t) => [
          t.brand,
          t.name,
          t.teaType.name,
          t.country ?? '',
          t.tags.join(';'),
          t.quantity.toString(),
          t.ratings.packaging?.toString() ?? '',
          t.ratings.taste?.toString() ?? '',
        ].map((c) => '"${c.replaceAll('"', '""')}"').join(','));
    final csv = '$header\n${rows.join('\n')}';
    await SharePlus.instance.share(
      ShareParams(
        text: csv,
        subject: 'tea_collection.csv',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final isAdmin = ref.watch(isAdminProvider).value ?? false;
    final user = ref.watch(currentUserProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: ListView(
        children: [
          // Language
          ListTile(
            title: const Text('Язык'),
            subtitle: Text(locale?.languageCode == 'en' ? 'English' : 'Русский'),
            trailing: DropdownButton<String>(
              value: locale?.languageCode ?? 'ru',
              items: const [
                DropdownMenuItem(value: 'ru', child: Text('Русский')),
                DropdownMenuItem(value: 'en', child: Text('English')),
              ],
              onChanged: (lang) {
                if (lang != null) {
                  ref
                      .read(localeProvider.notifier)
                      .setLocale(Locale(lang));
                }
              },
            ),
          ),

          // Admin-only section
          if (isAdmin) ...[
            const Divider(),
            ListTile(
              title: const Text('Публичный каталог'),
              subtitle: const Text('Анонимный доступ к коллекции'),
              trailing: _loadingCatalogue
                  ? const CircularProgressIndicator()
                  : Switch(
                      value: _publicCatalogue,
                      onChanged: _togglePublicCatalogue,
                    ),
            ),
            ListTile(
              title: const Text('Предложения обмена'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.proposals),
            ),
            ListTile(
              title: const Text('Управление пользователями'),
              leading: const Icon(Icons.manage_accounts),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.userManagement),
            ),
            ListTile(
              title: const Text('Справочники'),
              leading: const Icon(Icons.library_books_outlined),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.referenceData),
            ),
            const Divider(),
            ListTile(
              title: const Text('Экспорт в JSON'),
              leading: const Icon(Icons.download),
              onTap: _exportJson,
            ),
            ListTile(
              title: const Text('Экспорт в CSV'),
              leading: const Icon(Icons.table_rows),
              onTap: _exportCsv,
            ),
          ],

          // Sign out
          if (user != null) ...[
            const Divider(),
            ListTile(
              title: const Text('Выйти'),
              leading: const Icon(Icons.logout),
              onTap: () async {
                await ref.read(authServiceProvider).signOut();
                if (context.mounted) context.go(AppRoutes.signIn);
              },
            ),
          ],
        ],
      ),
    );
  }
}
