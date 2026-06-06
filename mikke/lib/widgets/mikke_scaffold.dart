import 'package:flutter/material.dart';

import '../utils/app_routes.dart';

enum MikkeTab { home, list, settings }

class MikkeScaffold extends StatelessWidget {
  const MikkeScaffold({
    super.key,
    required this.currentTab,
    this.appBar,
    this.body,
    this.floatingActionButton,
  });

  final MikkeTab currentTab;
  final PreferredSizeWidget? appBar;
  final Widget? body;
  final Widget? floatingActionButton;

  void _dismissMessages(BuildContext context) {
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentTab.index,
        onDestinationSelected: (index) {
          _dismissMessages(context);
          navigateToTab(context, MikkeTab.values[index], currentTab);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'ホーム'),
          NavigationDestination(icon: Icon(Icons.list_alt_outlined), selectedIcon: Icon(Icons.list_alt), label: '一覧'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: '設定'),
        ],
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollStartNotification || notification is UserScrollNotification) {
            _dismissMessages(context);
          }
          return false;
        },
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTapDown: (_) => _dismissMessages(context),
          child: body,
        ),
      ),
    );
  }
}
