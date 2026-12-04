import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../controller/nav_bar_controller.dart';
import '../model/nav_bar_data.dart';
import '../model/nav_bar_item.dart';
import 'floating_navigation_bar.dart';
import 'root_with_nav_bar.dart';

class NavBarHost extends StatefulWidget {
  const NavBarHost({required this.controller, required this.navigationShell, super.key});

  final NavBarController controller;
  final StatefulNavigationShell navigationShell;

  @override
  State<NavBarHost> createState() => _NavBarHostState();
}

class _NavBarHostState extends State<NavBarHost> {
  static const _branchItems = [NavBarItem.cards, NavBarItem.settings];

  @override
  void initState() {
    super.initState();
    widget.controller.onOpened();
  }

  bool get _isBranchRoot {
    final shell = widget.navigationShell;
    final branch = shell.route.branches[shell.currentIndex];
    return shell.shellRouteContext.routerState.fullPath == branch.defaultRoute?.path;
  }

  void _onItemTapped(NavBarItem item) {
    widget.controller.onItemSelected(item);
    final branchIndex = _branchItems.indexOf(item);
    if (branchIndex != -1) {
      widget.navigationShell.goBranch(branchIndex, initialLocation: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final navBar = _isBranchRoot
        ? FloatingNavigationBar(
            data: NavBarData(
              items: NavBarItem.values,
              selectedItem: _branchItems[widget.navigationShell.currentIndex],
            ),
            onItemTapped: _onItemTapped,
          )
        : null;
    return RootWithNavBar(body: widget.navigationShell, navBar: navBar);
  }
}
