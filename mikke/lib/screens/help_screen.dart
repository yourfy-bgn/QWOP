import 'package:flutter/material.dart';

import '../components/card.dart';
import '../widgets/mikke_scaffold.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MikkeScaffold(
      currentTab: MikkeTab.settings,
      appBar: AppBar(title: const Text('ヘルプ')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: const [
          _HelpCard(title: '登録', body: '物の名前と置き場所を入れて保存します。場所の写真だけでも登録できます。'),
          SizedBox(height: 12),
          _HelpCard(title: '検索', body: 'ホームの検索バーに物の名前を入力します。候補をタップすると詳細を開けます。'),
          SizedBox(height: 12),
          _HelpCard(title: '見つかった', body: '詳細画面で見つかったボタンを押すと、確認日時を記録します。'),
        ],
      ),
    );
  }
}

class _HelpCard extends StatelessWidget {
  const _HelpCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return ShadCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(body, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
