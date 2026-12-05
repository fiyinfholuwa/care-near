import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_colors.dart';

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

const facilityDestinations = [
  ShellDestination('Overview', Icons.insights_outlined, Icons.insights_rounded),
  ShellDestination('Listing', Icons.storefront_outlined, Icons.storefront_rounded),
  ShellDestination('Reviews', Icons.reviews_outlined, Icons.reviews_rounded),
  ShellDestination('Account', Icons.manage_accounts_outlined, Icons.manage_accounts_rounded),
];

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell, required this.destinations});
  final StatefulNavigationShell shell;
  final List<ShellDestination> destinations;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: shell,
        bottomNavigationBar: FloatingNavBar(
          destinations: destinations,
          index: shell.currentIndex,
          onSelect: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        ),
      );
}

/// Floating pill navigation: icons only, the selected tab expands to show its
/// label so long names never wrap on small phones.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({super.key, required this.destinations, required this.index, required this.onSelect});
  final List<ShellDestination> destinations;
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(14, 0, 14, bottom > 0 ? bottom - 6 : 12),
      child: Container(
        height: 66,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(color: AppColors.ink.withValues(alpha: .25), blurRadius: 24, offset: const Offset(0, 10)),
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < destinations.length; i++)
              Expanded(
                flex: i == index ? 2 : 1,
                child: _NavItem(
                  destination: destinations[i],
                  selected: i == index,
                  onTap: () => onSelect(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.destination, required this.selected, required this.onTap});
  final ShellDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: destination.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              height: 46,
              padding: EdgeInsets.symmetric(horizontal: selected ? 14 : 0),
              decoration: BoxDecoration(
                color: selected ? AppColors.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    selected ? destination.selectedIcon : destination.icon,
                    color: selected ? AppColors.ink : Colors.white.withValues(alpha: .62),
                    size: 24,
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    child: selected
                        ? Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Text(
                              destination.label,
                              maxLines: 1,
                              overflow: TextOverflow.fade,
                              softWrap: false,
                              style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 13.5),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
