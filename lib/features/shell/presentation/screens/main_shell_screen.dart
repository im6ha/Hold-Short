import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';

/// Hosts the four bottom-navigation tabs. Each tab keeps its own state.
class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final index = navigationShell.currentIndex;
    return PopScope(
      // Back on any tab other than Home goes to Home first.
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) navigationShell.goBranch(0);
      },
      child: Scaffold(
        body: SafeArea(bottom: false, child: navigationShell),
        bottomNavigationBar: AppBottomNavBar(
          currentIndex: index,
          onTap: (i) => navigationShell.goBranch(i, initialLocation: i == index),
        ),
      ),
    );
  }
}
