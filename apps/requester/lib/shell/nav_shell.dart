import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mano_ui/mano_ui.dart';

/// The signed-in frame: the current tab above, the bottom bar below.
class NavShell extends StatelessWidget {
  const NavShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const _items = [
    ManoNavItem(icon: Icons.home_outlined, label: 'Inicio'),
    ManoNavItem(icon: Icons.work_outline, label: 'Actividad'),
    ManoNavItem(icon: Icons.chat_bubble_outline, label: 'Bandeja'),
    ManoNavItem(icon: Icons.person_outline, label: 'Perfil'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: ManoBottomNavBar(
        items: _items,
        currentIndex: navigationShell.currentIndex,
        onTap: navigationShell.goBranch,
      ),
    );
  }
}
