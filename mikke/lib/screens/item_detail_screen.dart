import 'dart:io';

import 'package:flutter/material.dart';

import '../database/app_database.dart';
import '../models/item.dart';
import '../utils/date_format.dart';
import 'edit_item_screen.dart';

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

  Future<void> _markNotFound() async {
    await AppDatabase.instance.markNotFound(widget.itemId);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ここにはなかった記録を残しました')));
  }

  Future<void> _edit(Item item) async {
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => EditItemScreen(item: item)));
    if (changed == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final item = _item;
    return Scaffold(
      appBar: AppBar(title: const Text('詳細')),
      body: item == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                _ImageSection(item: item),
                const SizedBox(height: 20),
                Text(item.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _InfoRow(icon: Icons.place_outlined, label: '場所', value: item.location.isEmpty ? '写真を確認' : item.location),
                _InfoRow(icon: Icons.notes_outlined, label: 'メモ', value: item.memo.isEmpty ? '未入力' : item.memo),
                _InfoRow(icon: Icons.update, label: '最終更新日', value: formatDate(item.updatedAt)),
                if (item.confirmedAt != null) _InfoRow(icon: Icons.check_circle_outline, label: '確認日', value: formatDate(item.confirmedAt!)),
                if (item.notFoundFlag) const Padding(padding: EdgeInsets.only(top: 8), child: Chip(label: Text('ここにはなかった'))),
                const SizedBox(height: 24),
                FilledButton.icon(onPressed: _markFound, icon: const Icon(Icons.check), label: const Text('見つかった')),
                const SizedBox(height: 10),
                OutlinedButton.icon(onPressed: _markNotFound, icon: const Icon(Icons.report_gmailerrorred_outlined), label: const Text('ここにはなかった')),
                const SizedBox(height: 10),
                OutlinedButton.icon(onPressed: () => _edit(item), icon: const Icon(Icons.edit_outlined), label: const Text('編集')),
              ],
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
        height: 220,
        decoration: BoxDecoration(color: const Color(0xFFE8EEE9), borderRadius: BorderRadius.circular(8)),
        child: const Icon(Icons.inventory_2_outlined, size: 64, color: Color(0xFF6D7A72)),
      );
    }
    return Column(
      children: paths.map((path) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(File(path), height: 220, width: double.infinity, fit: BoxFit.cover),
          ),
        );
      }).toList(),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        subtitle: Text(value),
      ),
    );
  }
}
