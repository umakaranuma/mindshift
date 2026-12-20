import 'package:flutter/material.dart';

import 'screens/insights_screen.dart';
import 'screens/timeline_screen.dart';
import 'screens/today_screen.dart';
import 'screens/you_screen.dart';
import 'widgets/common.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  static const _items = [
    NavItemData(Icons.today_rounded, 'Today'),
    NavItemData(Icons.timeline_rounded, 'Timeline'),
    NavItemData(Icons.bar_chart_rounded, 'Insights'),
    NavItemData(Icons.person_rounded, 'You'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _tab,
        children: [
          TodayScreen(onOpenYou: () => setState(() => _tab = 3)),
          const TimelineScreen(),
          InsightsScreen(onOpenYou: () => setState(() => _tab = 3)),
          const YouScreen(),
        ],
      ),
      floatingActionButton: null,
      bottomNavigationBar: FloatingNav(
        index: _tab,
        items: _items,
        onTap: (i) => setState(() => _tab = i),
      ),
    );
  }
}
