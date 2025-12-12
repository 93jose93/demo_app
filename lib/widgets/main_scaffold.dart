import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainScaffold extends StatelessWidget {
  final Widget body;
  final String title;
  final List<Widget>? actions;

  const MainScaffold({
    super.key,
    required this.body,
    required this.title,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final currentPath = GoRouterState.of(context).uri.path;
    final showBottomNav = currentPath == '/api-list' || currentPath == '/prefs';
    
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: actions,
      ),
      body: body,
      bottomNavigationBar: showBottomNav
          ? NavigationBar(
              selectedIndex: _getSelectedIndex(currentPath),
              onDestinationSelected: (index) {
                switch (index) {
                  case 0:
                    context.go('/api-list');
                    break;
                  case 1:
                    context.go('/prefs');
                    break;
                }
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.cloud_download_outlined),
                  selectedIcon: Icon(Icons.cloud_download),
                  label: 'API',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bookmark_outline),
                  selectedIcon: Icon(Icons.bookmark),
                  label: 'Guardados',
                ),
              ],
            )
          : null,
    );
  }

  int _getSelectedIndex(String path) {
    if (path == '/prefs') {
      return 1;
    }
    return 0;
  }
}

