import 'package:flutter/material.dart';

import '../components/card.dart';
import '../widgets/mikke_scaffold.dart';

class AppInfoScreen extends StatelessWidget {
  const AppInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MikkeScaffold(
      currentTab: MikkeTab.settings,
      appBar: AppBar(title: const Text('アプリ情報')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          ShadCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('みっけ！', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text('Version 0.1', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text('個人利用・端末内保存・オフライン対応', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
