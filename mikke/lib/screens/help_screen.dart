import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ヘルプ')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: const [
          Card(child: ListTile(title: Text('登録'), subtitle: Text('物の名前と置き場所を入れて保存します。場所の写真だけでも登録できます。'))),
          Card(child: ListTile(title: Text('検索'), subtitle: Text('ホームの検索バーに物の名前を入力します。候補をタップすると詳細を開けます。'))),
          Card(child: ListTile(title: Text('見つかった'), subtitle: Text('詳細画面で見つかったボタンを押すと、確認日時を記録します。'))),
        ],
      ),
    );
  }
}
