import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../i18n.dart';
import '../session.dart';

/// The three tabs: Today, Leads and More, in a bottom bar.
class Shell extends StatelessWidget {
  const Shell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  static const _paths = ['/', '/leads', '/more'];

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final session = SessionScope.of(context);
    final index = location.startsWith('/leads')
        ? 1
        : location.startsWith('/more')
        ? 2
        : 0;
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => context.go(_paths[i]),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.today_outlined),
            selectedIcon: const Icon(Icons.today),
            label: s.tabToday,
          ),
          NavigationDestination(
            icon: const Icon(Icons.people_alt_outlined),
            selectedIcon: const Icon(Icons.people_alt),
            label: s.tabLeads,
          ),
          NavigationDestination(
            icon: Badge(isLabelVisible: session.update != null, child: const Icon(Icons.more_horiz)),
            label: s.tabMore,
          ),
        ],
      ),
    );
  }
}
