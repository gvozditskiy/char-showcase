import 'package:equatable/equatable.dart';

import 'nav_bar_item.dart';

class NavBarData extends Equatable {
  const NavBarData({required this.items, required this.selectedItem});

  final List<NavBarItem> items;
  final NavBarItem selectedItem;

  @override
  List<Object?> get props => [items, selectedItem];
}
