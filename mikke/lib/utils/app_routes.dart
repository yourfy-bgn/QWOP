import 'package:flutter/material.dart';

import '../screens/home_screen.dart';
import '../screens/item_list_screen.dart';
import '../screens/settings_screen.dart';
import '../widgets/mikke_scaffold.dart';

void navigateToTab(BuildContext context, MikkeTab target, MikkeTab current) {
  if (target == current) return;

  Widget screen;
  switch (target) {
    case MikkeTab.home:
      screen = const HomeScreen();
      break;
    case MikkeTab.list:
      screen = const ItemListScreen();
      break;
    case MikkeTab.settings:
      screen = const SettingsScreen();
      break;
  }

  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => screen),
    (route) => false,
  );
}

void goHome(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const HomeScreen()),
    (route) => false,
  );
}
