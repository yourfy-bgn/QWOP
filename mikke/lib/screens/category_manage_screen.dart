import 'package:flutter/material.dart';

import '../components/card.dart';
import '../components/input.dart';
import '../database/app_database.dart';
import '../models/category.dart';
import '../widgets/mikke_scaffold.dart';

class CategoryManageScreen extends StatefulWidget {
  const CategoryManageScreen({super.key});

  @override
  State<CategoryManageScreen> createState() => _CategoryManageScreenState();
}

class _CategoryManageScreenState extends State<CategoryManageScreen> {
  final _controller = TextEditingController();
  List<Category> _categories = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final categories = await AppDatabase.instance.getCategories();
    if (!mounted) return;
    setState(() => _categories = categories);
  }

  Future<void> _add() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    try {
      await AppDatabase.instance.addCategory(name);
      _controller.clear();
      _load();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('同じ名前のカテゴリがあります')));
    }
  }

  Future<void> _delete(Category category) async {
    if (category.id == null) return;
    await AppDatabase.instance.deleteCategory(category.id!);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return MikkeScaffold(
      currentTab: MikkeTab.settings,
      appBar: AppBar(title: const Text('カテゴリ管理')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          ShadCard(
            child: Row(
              children: [
                Expanded(
                  child: ShadInput(
                    controller: _controller,
                    placeholder: 'カテゴリ名',
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(onPressed: _add, icon: const Icon(Icons.add)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ShadCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: _categories.map((category) {
                return ListTile(
                  title: Text(category.name),
                  trailing: IconButton(
                    tooltip: '削除',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(category),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
