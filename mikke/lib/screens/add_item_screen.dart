import 'package:flutter/material.dart';

import 'item_form_screen.dart';
import 'item_list_screen.dart';

class AddItemScreen extends StatelessWidget {
  const AddItemScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ItemFormScreen(
      title: '登録',
      onSaved: (item) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ItemListScreen()));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${item.name}を登録しました'),
            action: SnackBarAction(
              label: '続けて登録',
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddItemScreen())),
            ),
          ),
        );
      },
    );
  }
}
