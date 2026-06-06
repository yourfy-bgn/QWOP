import 'package:flutter/material.dart';

import '../components/dialog.dart';
import '../database/app_database.dart';
import '../models/item.dart';
import '../utils/app_routes.dart';
import '../widgets/item_card.dart';
import '../widgets/mikke_scaffold.dart';
import 'add_item_screen.dart';
import 'item_detail_screen.dart';

class ItemListScreen extends StatefulWidget {
  const ItemListScreen({super.key, this.registeredItemName});

  final String? registeredItemName;

  @override
  State<ItemListScreen> createState() => _ItemListScreenState();
}

class _ItemListScreenState extends State<ItemListScreen> {
  List<Item> _items = [];
  bool _shownRegisteredMessage = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_shownRegisteredMessage && widget.registeredItemName != null) {
      _shownRegisteredMessage = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.registeredItemName}を登録しました'),
            action: SnackBarAction(
              label: '続けて登録',
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddItemScreen())),
            ),
          ),
        );
      });
    }
  }

  Future<void> _load() async {
    final items = await AppDatabase.instance.getAllItems();
    if (!mounted) return;
    setState(() => _items = items);
  }

  Future<bool> _goHome() async {
    goHome(context);
    return false;
  }

  Future<void> _confirmDelete(Item item) async {
    final shouldDelete = await showShadConfirmDialog(
      context: context,
      title: '削除しますか？',
      message: '「${item.name}」を削除します。この操作は取り消せません。',
      confirmLabel: '削除',
      destructive: true,
    );

    if (!shouldDelete || item.id == null) return;
    await AppDatabase.instance.deleteItem(item.id!);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${item.name}を削除しました')));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          goHome(context);
        }
      },
      child: MikkeScaffold(
        currentTab: MikkeTab.list,
        appBar: AppBar(
          title: const Text('登録したもの'),
          leading: BackButton(onPressed: _goHome),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddItemScreen()));
            _load();
          },
          child: const Icon(Icons.add),
        ),
        body: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              if (_items.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(child: Text('まだ登録がありません')),
                ),
              for (final item in _items)
                ItemCard(
                  item: item,
                  trailing: IconButton(
                    tooltip: '削除',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _confirmDelete(item),
                  ),
                  onTap: () async {
                    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ItemDetailScreen(itemId: item.id!)));
                    _load();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
