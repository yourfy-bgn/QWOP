import 'package:flutter/material.dart';

import 'item_form_screen.dart';
import 'item_list_screen.dart';

class AddItemScreen extends StatelessWidget {
  const AddItemScreen({super.key, this.initialName});

  final String? initialName;

  @override
  Widget build(BuildContext context) {
    return ItemFormScreen(
      title: '登録',
      initialName: initialName,
      onSaved: (item) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => ItemListScreen(registeredItemName: item.name),
          ),
        );
      },
    );
  }
}
