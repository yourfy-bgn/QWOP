import 'package:flutter/material.dart';

import '../components/button.dart';
import '../components/card.dart';
import '../database/app_database.dart';
import '../models/item.dart';
import '../widgets/item_card.dart';
import '../widgets/mikke_scaffold.dart';
import 'add_item_screen.dart';
import 'item_detail_screen.dart';

class SearchResultScreen extends StatefulWidget {
  const SearchResultScreen({super.key, required this.query, required this.initialResults});

  final String query;
  final List<Item> initialResults;

  @override
  State<SearchResultScreen> createState() => _SearchResultScreenState();
}

class _SearchResultScreenState extends State<SearchResultScreen> {
  late List<Item> _items = widget.initialResults;
  List<Item> _similar = [];
  String _sort = 'created_desc';

  @override
  void initState() {
    super.initState();
    _loadSimilarIfNeeded();
  }

  Future<void> _loadSimilarIfNeeded() async {
    if (_items.isNotEmpty) return;
    final similar = await AppDatabase.instance.similarItems(widget.query);
    if (!mounted) return;
    setState(() => _similar = similar);
  }

  void _sortItems(String value) {
    setState(() {
      _sort = value;
      _items = [..._items];
      switch (_sort) {
        case 'name_asc':
          _items.sort((a, b) => a.name.compareTo(b.name));
          break;
        case 'updated_desc':
          _items.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
          break;
        default:
          _items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
    });
  }

  Future<void> _open(Item item) async {
    await AppDatabase.instance.incrementSearchCount(item.id!);
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ItemDetailScreen(itemId: item.id!)));
  }

  @override
  Widget build(BuildContext context) {
    final hasResults = _items.isNotEmpty;
    return MikkeScaffold(
      currentTab: MikkeTab.home,
      appBar: AppBar(title: Text('「${widget.query}」の検索結果')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (hasResults) ...[
            ShadCard(
              margin: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(child: Text('${_items.length}件見つかりました', style: Theme.of(context).textTheme.bodyMedium)),
                  DropdownButton<String>(
                    value: _sort,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 'created_desc', child: Text('登録日順')),
                      DropdownMenuItem(value: 'updated_desc', child: Text('更新日順')),
                      DropdownMenuItem(value: 'name_asc', child: Text('名前順')),
                    ],
                    onChanged: (value) {
                      if (value != null) _sortItems(value);
                    },
                  ),
                ],
              ),
            ),
            for (final item in _items) ItemCard(item: item, onTap: () => _open(item)),
          ] else ...[
            ShadCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('見つかりませんでした', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text('この名前で新しく登録できます。', style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  ShadButton(
                    label: '新しく登録する',
                    icon: Icons.add,
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AddItemScreen(initialName: widget.query))),
                  ),
                ],
              ),
            ),
            if (_similar.isNotEmpty) ...[
              const SizedBox(height: 18),
              const ShadSectionTitle(title: '似ている候補'),
              for (final item in _similar) ItemCard(item: item, onTap: () => _open(item)),
            ],
          ],
        ],
      ),
    );
  }
}
