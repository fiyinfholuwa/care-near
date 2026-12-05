import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ShellDestination {
  const ShellDestination(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// PRD §4.1 primary navigation: Home | Discover | Consultations | Appointments | Profile.
const patientDestinations = [
  ShellDestination('Home', Icons.home_outlined, Icons.home_rounded),
  ShellDestination('Discover', Icons.explore_outlined, Icons.explore_rounded),
  ShellDestination('Consults', Icons.forum_outlined, Icons.forum_rounded),
  ShellDestination('Bookings', Icons.event_outlined, Icons.event_rounded),
  ShellDestination('Profile', Icons.person_outline_rounded, Icons.person_rounded),
];

const doctorDestinations = [
  ShellDestination('Dashboard', Icons.space_dashboard_outlined, Icons.space_dashboard_rounded),
  ShellDestination('Schedule', Icons.calendar_month_outlined, Icons.calendar_month_rounded),
  ShellDestination('Patients', Icons.groups_outlined, Icons.groups_rounded),
  ShellDestination('Earnings', Icons.payments_outlined, Icons.payments_rounded),
  ShellDestination('Profile', Icons.badge_outlined, Icons.badge_rounded),
];

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell, required this.destinations});
  final StatefulNavigationShell shell;
  final List<ShellDestination> destinations;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: shell,
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFE2E8F0)))),
          child: NavigationBar(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
            destinations: [
              for (final d in destinations)
                NavigationDestination(icon: Icon(d.icon), selectedIcon: Icon(d.selectedIcon), label: d.label),
            ],
          ),
        ),
      );
}
