import 'package:flutter/material.dart';

import '../models/item.dart';
import 'item_form_screen.dart';

class EditItemScreen extends StatelessWidget {
  const EditItemScreen({super.key, required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) {
    return ItemFormScreen(
      title: '編集',
      item: item,
      onSaved: (_) => Navigator.of(context).pop(true),
    );
  }
}
