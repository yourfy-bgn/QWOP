import 'dart:io';

import 'package:flutter/material.dart';

import '../components/button.dart';
import '../components/card.dart';
import '../components/dialog.dart';
import '../database/app_database.dart';
import '../models/item.dart';
import '../utils/date_format.dart';
import '../widgets/mikke_scaffold.dart';
import 'edit_item_screen.dart';
import 'item_list_screen.dart';

class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({super.key, required this.itemId});

  final int itemId;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  Item? _item;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final item = await AppDatabase.instance.getItem(widget.itemId);
    if (!mounted) return;
    setState(() => _item = item);
  }

  Future<void> _markFound() async {
    await AppDatabase.instance.markFound(widget.itemId);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('見つかった記録を更新しました')));
  }

  Future<void> _showNotFoundOptions(Item item) async {
    final action = await showModalBottomSheet<_NotFoundAction>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ここにはなかった', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text('次にどう記録しますか？', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 12),
                ShadCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  onTap: () => Navigator.of(context).pop(_NotFoundAction.editLocation),
                  child: const _SheetOption(title: '別の場所を探す', subtitle: '編集画面で場所を更新します'),
                ),
                ShadCard(
                  onTap: () => Navigator.of(context).pop(_NotFoundAction.markUnknown),
                  child: const _SheetOption(title: '場所不明にしておく', subtitle: 'この場所にはない可能性として表示します'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) return;
    switch (action) {
      case _NotFoundAction.editLocation:
        await _edit(item);
        break;
      case _NotFoundAction.markUnknown:
        await _markLocationUnknown();
        break;
    }
  }

  Future<void> _markLocationUnknown() async {
    await AppDatabase.instance.markNotFound(widget.itemId);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('場所不明として記録しました')));
  }

  Future<void> _edit(Item item) async {
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => EditItemScreen(item: item)));
    if (changed == true) _load();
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
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const ItemListScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = _item;
    return MikkeScaffold(
      currentTab: MikkeTab.list,
      appBar: AppBar(title: const Text('詳細')),
      body: item == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                ShadCard(padding: EdgeInsets.zero, child: _ImageSection(item: item)),
                const SizedBox(height: 16),
                ShadCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 14),
                      if (item.notFoundFlag) ...[
                        const _WarningBanner(),
                        const SizedBox(height: 12),
                      ],
                      _InfoLine(label: '場所', value: item.location.isEmpty ? '写真を確認' : item.location),
                      _InfoLine(label: 'メモ', value: item.memo.isEmpty ? '未入力' : item.memo),
                      _InfoLine(label: '最終更新日', value: formatDate(item.updatedAt)),
                      if (item.confirmedAt != null) _InfoLine(label: '最後に見つけた日', value: formatDate(item.confirmedAt!)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ShadButton(label: '見つかった', icon: Icons.check, onPressed: _markFound),
                const SizedBox(height: 10),
                ShadButton(
                  label: 'ここにはなかった',
                  icon: Icons.report_gmailerrorred_outlined,
                  variant: ShadButtonVariant.secondary,
                  onPressed: () => _showNotFoundOptions(item),
                ),
                const SizedBox(height: 10),
                ShadButton(
                  label: '編集',
                  icon: Icons.edit_outlined,
                  variant: ShadButtonVariant.secondary,
                  onPressed: () => _edit(item),
                ),
                const SizedBox(height: 10),
                ShadButton(
                  label: '削除',
                  icon: Icons.delete_outline,
                  variant: ShadButtonVariant.destructive,
                  onPressed: () => _confirmDelete(item),
                ),
              ],
            ),
    );
  }
}

enum _NotFoundAction { editLocation, markUnknown }

class _SheetOption extends StatelessWidget {
  const _SheetOption({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _WarningBanner extends StatelessWidget {
  const _WarningBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: const Text(
        'この場所にはない可能性があります',
        style: TextStyle(color: Color(0xFF92400E), fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _ImageSection extends StatelessWidget {
  const _ImageSection({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) {
    final paths = [item.locationImagePath, item.itemImagePath].whereType<String>().toList();
    if (paths.isEmpty) {
      return Container(
        height: 240,
        color: const Color(0xFFF5F5F5),
        child: const Icon(Icons.inventory_2_outlined, size: 56, color: Color(0xFF737373)),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.file(File(paths.first), height: 240, width: double.infinity, fit: BoxFit.cover),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
