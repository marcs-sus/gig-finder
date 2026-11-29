// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/shell_controller.dart';
import 'tabs/home_tab.dart';
import 'tabs/my_gigs_tab.dart';
import 'tabs/search_gigs_tab.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ShellController>(
      create: (_) => ShellController(),
      child: const _AppShellView(),
    );
  }
}

class _AppShellView extends StatelessWidget {
  const _AppShellView();

  static const List<Widget> _screens = <Widget>[
    HomeTab(),
    MyGigsTab(),
    SearchGigsTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final shell = context.watch<ShellController>();

    return Scaffold(
      body: IndexedStack(index: shell.tabIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: shell.tabIndex,
        onTap: (index) => context.read<ShellController>().selectTab(index),
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt_outlined),
            activeIcon: Icon(Icons.list_alt),
            label: 'My Gigs',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
        ],
      ),
    );
  }
}
