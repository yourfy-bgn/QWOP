import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../components/button.dart';
import '../components/card.dart';
import '../components/input.dart';
import '../database/app_database.dart';
import '../models/category.dart';
import '../models/item.dart';
import '../utils/image_storage.dart';
import '../widgets/mikke_scaffold.dart';

class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({
    super.key,
    required this.title,
    required this.onSaved,
    this.item,
    this.initialName,
  });

  final String title;
  final Item? item;
  final String? initialName;
  final ValueChanged<Item> onSaved;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _memoController = TextEditingController();
  final _picker = ImagePicker();

  List<Category> _categories = [];
  int? _categoryId;
  String? _itemImagePath;
  String? _locationImagePath;
  bool _saving = false;

  bool get _isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null) {
      _nameController.text = item.name;
      _locationController.text = item.location;
      _memoController.text = item.memo;
      _categoryId = item.categoryId;
      _itemImagePath = item.itemImagePath;
      _locationImagePath = item.locationImagePath;
    } else if (widget.initialName?.trim().isNotEmpty ?? false) {
      _nameController.text = widget.initialName!.trim();
    }
    _loadCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    final categories = await AppDatabase.instance.getCategories();
    if (!mounted) return;
    setState(() => _categories = categories);
  }

  Future<void> _pickImage(bool forLocation) async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 82);
    if (picked == null) return;
    final savedPath = await ImageStorage.saveImage(picked.path);
    if (!mounted) return;
    setState(() {
      if (forLocation) {
        _locationImagePath = savedPath;
      } else {
        _itemImagePath = savedPath;
      }
    });
  }

  Future<void> _save() async {
    final locationOk = _locationController.text.trim().isNotEmpty || _locationImagePath != null || _itemImagePath != null;
    if (!_formKey.currentState!.validate() || !locationOk) {
      if (!locationOk) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('場所を入力するか、写真を1枚追加してください')));
      }
      return;
    }

    setState(() => _saving = true);
    final now = DateTime.now();
    final original = widget.item;
    var item = Item(
      id: original?.id,
      name: _nameController.text.trim(),
      location: _locationController.text.trim(),
      memo: _memoController.text.trim(),
      itemImagePath: _itemImagePath,
      locationImagePath: _locationImagePath,
      categoryId: _categoryId,
      searchCount: original?.searchCount ?? 0,
      notFoundFlag: original?.notFoundFlag ?? false,
      createdAt: original?.createdAt ?? now,
      updatedAt: now,
      confirmedAt: original?.confirmedAt,
    );

    if (_isEdit) {
      await AppDatabase.instance.updateItem(item);
    } else {
      final id = await AppDatabase.instance.insertItem(item);
      item = item.copyWith(id: id);
    }
    if (!mounted) return;
    setState(() => _saving = false);
    widget.onSaved(item);
  }

  @override
  Widget build(BuildContext context) {
    return MikkeScaffold(
      currentTab: MikkeTab.list,
      appBar: AppBar(title: Text(widget.title)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            ShadCard(
              child: Column(
                children: [
                  ShadInput(
                    controller: _nameController,
                    label: '名前 *',
                    placeholder: '例：体温計',
                    prefixIcon: Icons.sell_outlined,
                    validator: (value) => value == null || value.trim().isEmpty ? '名前を入力してください' : null,
                  ),
                  const SizedBox(height: 12),
                  ShadInput(
                    controller: _locationController,
                    label: '場所',
                    placeholder: '例：リビングの引き出し',
                    prefixIcon: Icons.place_outlined,
                  ),
                  const SizedBox(height: 12),
                  ShadInput(
                    controller: _memoController,
                    label: 'メモ',
                    placeholder: '探す時の手がかり',
                    prefixIcon: Icons.notes_outlined,
                    minLines: 3,
                    maxLines: 5,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int?>(
                    initialValue: _categoryId,
                    decoration: const InputDecoration(labelText: 'カテゴリ', prefixIcon: Icon(Icons.category_outlined)),
                    items: [
                      const DropdownMenuItem<int?>(value: null, child: Text('未選択')),
                      ..._categories.map((category) => DropdownMenuItem<int?>(value: category.id, child: Text(category.name))),
                    ],
                    onChanged: (value) => setState(() => _categoryId = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ShadCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('写真', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text('最大2枚まで。置き場所の写真を優先すると見つけやすくなります。', style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _ImagePickerTile(label: '物', path: _itemImagePath, onTap: () => _pickImage(false), onClear: () => setState(() => _itemImagePath = null))),
                      const SizedBox(width: 10),
                      Expanded(child: _ImagePickerTile(label: '置き場所', path: _locationImagePath, onTap: () => _pickImage(true), onClear: () => setState(() => _locationImagePath = null))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            ShadButton(
              label: _isEdit ? '保存' : '登録する',
              icon: _saving ? null : Icons.check,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePickerTile extends StatelessWidget {
  const _ImagePickerTile({required this.label, required this.path, required this.onTap, required this.onClear});

  final String label;
  final String? path;
  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        height: 136,
        decoration: BoxDecoration(
          color: const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE5E5E5)),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: path == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_a_photo_outlined, size: 20, color: Color(0xFF737373)),
                        const SizedBox(height: 8),
                        Text(label, style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    )
                  : ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(File(path!), fit: BoxFit.cover)),
            ),
            if (path != null)
              Positioned(
                top: 4,
                right: 4,
                child: IconButton.filledTonal(
                  visualDensity: VisualDensity.compact,
                  onPressed: onClear,
                  icon: const Icon(Icons.close),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
