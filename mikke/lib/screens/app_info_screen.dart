import 'package:flutter/material.dart';

class AppInfoScreen extends StatelessWidget {
  const AppInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('アプリ情報')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: const [
          Card(
            child: ListTile(
              leading: Icon(Icons.search),
              title: Text('みっけ！'),
              subtitle: Text('Version 0.1\n個人利用・端末内保存・オフライン対応'),
            ),
          ),
        ],
      ),
    );
  }
}
