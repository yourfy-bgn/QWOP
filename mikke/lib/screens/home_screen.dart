import 'package:flutter/material.dart';

import '../components/button.dart';
import '../components/card.dart';
import '../components/input.dart';
import '../database/app_database.dart';
import '../models/item.dart';
import '../widgets/item_card.dart';
import '../widgets/mikke_scaffold.dart';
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
    final recent = await db.getRecentItems(limit: 3);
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
    return MikkeScaffold(
      currentTab: MikkeTab.home,
      appBar: AppBar(
        title: const Text('みっけ！'),
        actions: [
          IconButton(
            tooltip: '一覧',
            icon: const Icon(Icons.list_alt_outlined),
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
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
          children: [
            ShadCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('何を探しますか？', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ShadInput(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          placeholder: '物の名前を入力',
                          prefixIcon: Icons.search,
                          onChanged: _onQueryChanged,
                          onSubmitted: (_) => _runSearch(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ShadIconButton(
                        icon: Icons.arrow_forward,
                        tooltip: '検索',
                        onPressed: _runSearch,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (_suggestions.isNotEmpty) ...[
              const SizedBox(height: 12),
              ShadCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: _suggestions.map((item) {
                    return ListTile(
                      dense: true,
                      title: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(item.location.isEmpty ? '写真を確認' : item.location, maxLines: 1, overflow: TextOverflow.ellipsis),
                      onTap: () => _openFromSearch(item),
                    );
                  }).toList(),
                ),
              ),
            ],
            const SizedBox(height: 18),
            const ShadSectionTitle(title: 'よく探すもの'),
            if (_frequent.isEmpty) const _EmptyCard(text: '検索すると、よく探すものがここに出ます。'),
            for (final item in _frequent) ItemCard(item: item, onTap: () => _openFromSearch(item)),
            const SizedBox(height: 8),
            ShadSectionTitle(
              title: '最近追加したもの',
              action: TextButton(
                onPressed: () async {
                  await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ItemListScreen()));
                  _loadHome();
                },
                child: const Text('すべて'),
              ),
            ),
            if (_recent.isEmpty) const _EmptyCard(text: '右下の＋から最初の物を登録できます。'),
            for (final item in _recent)
              ItemCard(
                item: item,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ItemDetailScreen(itemId: item.id!))),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return ShadCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}
