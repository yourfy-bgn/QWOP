import 'package:flutter/material.dart';

import '../database/app_database.dart';
import '../models/item.dart';
import '../widgets/item_card.dart';
import 'add_item_screen.dart';
import 'item_detail_screen.dart';
import 'item_list_screen.dart';
import 'search_result_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  List<Item> _frequent = [];
  List<Item> _recent = [];
  List<Item> _suggestions = [];

  @override
  void initState() {
    super.initState();
    _loadHome();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadHome() async {
    final db = AppDatabase.instance;
    final frequent = await db.getFrequentItems();
    final recent = await db.getRecentItems(limit: 5);
    if (!mounted) return;
    setState(() {
      _frequent = frequent;
      _recent = recent;
    });
  }

  Future<void> _onQueryChanged(String value) async {
    if (value.trim().isEmpty) {
      setState(() => _suggestions = []);
      return;
    }
    final suggestions = await AppDatabase.instance.searchItems(value, limit: 5);
    if (!mounted) return;
    setState(() => _suggestions = suggestions);
  }

  Future<void> _openFromSearch(Item item) async {
    await AppDatabase.instance.incrementSearchCount(item.id!);
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ItemDetailScreen(itemId: item.id!)));
    _loadHome();
  }

  Future<void> _runSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;
    final results = await AppDatabase.instance.searchItems(query);
    if (!mounted) return;
    if (results.length == 1) {
      await _openFromSearch(results.first);
    } else {
      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => SearchResultScreen(query: query, initialResults: results)));
      _loadHome();
    }
  }

  Future<void> _openAdd() async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddItemScreen()));
    _loadHome();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('みっけ！', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: '一覧',
            icon: const Icon(Icons.list_alt),
            onPressed: () async {
              await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ItemListScreen()));
              _loadHome();
            },
          ),
          IconButton(
            tooltip: '設定',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(onPressed: _openAdd, child: const Icon(Icons.add)),
      body: RefreshIndicator(
        onRefresh: _loadHome,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(hintText: '物の名前を入力', prefixIcon: Icon(Icons.search)),
                    onChanged: _onQueryChanged,
                    onSubmitted: (_) => _runSearch(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(onPressed: _runSearch, icon: const Icon(Icons.arrow_forward)),
              ],
            ),
            if (_suggestions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: _suggestions.map((item) {
                    return ListTile(
                      dense: true,
                      leading: const Icon(Icons.search),
                      title: Text(item.name),
                      subtitle: Text(item.location.isEmpty ? '写真を確認' : item.location),
                      onTap: () => _openFromSearch(item),
                    );
                  }).toList(),
                ),
              ),
            ],
            const SizedBox(height: 24),
            _SectionHeader(title: 'よく探すもの', onSeeAll: null),
            if (_frequent.isEmpty) const _EmptyLine(text: '検索すると、よく探すものがここに出ます。'),
            for (final item in _frequent) ItemCard(item: item, onTap: () => _openFromSearch(item)),
            const SizedBox(height: 18),
            _SectionHeader(
              title: '最近追加したもの',
              onSeeAll: () async {
                await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ItemListScreen()));
                _loadHome();
              },
            ),
            if (_recent.isEmpty) const _EmptyLine(text: '右下の＋から最初の物を登録できます。'),
            for (final item in _recent) ItemCard(item: item, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ItemDetailScreen(itemId: item.id!)))),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.onSeeAll});

  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold))),
        if (onSeeAll != null) TextButton(onPressed: onSeeAll, child: const Text('すべて')),
      ],
    );
  }
}

class _EmptyLine extends StatelessWidget {
  const _EmptyLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: const Color(0xFF607068))),
    );
  }
}
