import 'package:flutter/material.dart';

import '../database/app_database.dart';
import '../models/item.dart';
import '../widgets/item_card.dart';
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
    return Scaffold(
      appBar: AppBar(title: Text('「${widget.query}」の検索結果')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (hasResults) ...[
            Row(
              children: [
                Expanded(child: Text('${_items.length}件見つかりました')),
                DropdownButton<String>(
                  value: _sort,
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
            const SizedBox(height: 8),
            for (final item in _items) ItemCard(item: item, onTap: () => _open(item)),
          ] else ...[
            const SizedBox(height: 32),
            const Icon(Icons.search_off_outlined, size: 64, color: Color(0xFF607068)),
            const SizedBox(height: 16),
            Text('見つかりませんでした', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddItemScreen())),
              icon: const Icon(Icons.add),
              label: const Text('新規登録する'),
            ),
            if (_similar.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text('似ている候補', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              for (final item in _similar) ItemCard(item: item, onTap: () => _open(item)),
            ],
          ],
        ],
      ),
    );
  }
}
