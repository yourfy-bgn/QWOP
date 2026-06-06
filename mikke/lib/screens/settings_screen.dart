import 'package:flutter/material.dart';

import '../components/card.dart';
import '../widgets/mikke_scaffold.dart';
import 'app_info_screen.dart';
import 'category_manage_screen.dart';
import 'help_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MikkeScaffold(
      currentTab: MikkeTab.settings,
      appBar: AppBar(title: const Text('設定')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          ShadCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                _SettingsTile(
                  title: 'カテゴリ管理',
                  subtitle: '分類を追加・削除します',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CategoryManageScreen())),
                ),
                const Divider(height: 1, color: Color(0xFFE5E5E5)),
                _SettingsTile(
                  title: 'ヘルプ',
                  subtitle: '登録と検索の使い方',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HelpScreen())),
                ),
                const Divider(height: 1, color: Color(0xFFE5E5E5)),
                _SettingsTile(
                  title: 'アプリ情報',
                  subtitle: 'バージョンと保存方式',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AppInfoScreen())),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({required this.title, required this.subtitle, required this.onTap});

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: const Icon(Icons.chevron_right, size: 18),
      onTap: onTap,
    );
  }
}
