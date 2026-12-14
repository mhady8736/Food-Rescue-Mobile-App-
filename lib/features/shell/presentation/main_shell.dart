import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/application/session.dart';
import '../../auth/domain/app_user.dart';
import '../../notifications/application/notification_providers.dart';

/// One tab of the bottom bar.
class ShellTab {
  const ShellTab(this.path, this.icon, this.selectedIcon, this.label);

  final String path;
  final IconData icon;
  final IconData selectedIcon;
  final String Function(AppLocalizations) label;
}

/// Donors: Home, My donations, Reservations, Notifications, Profile.
/// Receivers: Home, Browse, Reservations, Notifications, Profile.
/// Admins: Overview, Users, Donations, Notifications, Profile.
List<ShellTab> tabsFor(UserRole role) => [
  if (role == UserRole.admin) ...[
    ShellTab(AppRoutes.home, Icons.insights_outlined, Icons.insights, (l) => l.navOverview),
    ShellTab(AppRoutes.adminUsers, Icons.group_outlined, Icons.group, (l) => l.navUsers),
    ShellTab(AppRoutes.adminDonations, Icons.inventory_2_outlined, Icons.inventory_2, (l) => l.navAllDonations),
  ] else ...[
    ShellTab(AppRoutes.home, Icons.home_outlined, Icons.home, (l) => l.navHome),
    if (role == UserRole.donor)
      ShellTab(AppRoutes.myDonations, Icons.inventory_2_outlined, Icons.inventory_2, (l) => l.navMyDonations)
    else
      ShellTab(AppRoutes.browse, Icons.travel_explore_outlined, Icons.travel_explore, (l) => l.navBrowse),
    ShellTab(AppRoutes.reservations, Icons.event_note_outlined, Icons.event_note, (l) => l.navReservations),
  ],
  ShellTab(AppRoutes.notifications, Icons.notifications_none_outlined, Icons.notifications, (l) => l.navNotifications),
  ShellTab(AppRoutes.profile, Icons.person_outline, Icons.person, (l) => l.navProfile),
];

/// The frame around the main app pages: the page itself plus the bottom navigation bar.
class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(sessionProvider).user?.role ?? UserRole.receiver;
    final tabs = tabsFor(role);
    final location = GoRouterState.of(context).matchedLocation;
    final index = tabs.indexWhere((t) => location.startsWith(t.path));
    final l10n = context.l10n;
    // Live unread count (a Firestore stream): the badge updates by itself.
    final unread = ref.watch(unreadCountProvider).value ?? 0;

    Widget icon(ShellTab tab, IconData data, {Color? color}) {
      final child = Icon(data, color: color);
      if (tab.path != AppRoutes.notifications || unread == 0) return child;
      return Badge(
        label: Text(unread > 99 ? '99+' : '$unread'),
        backgroundColor: AppColors.danger,
        child: Semantics(label: l10n.unreadBadge(unread), child: child),
      );
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index < 0 ? 0 : index,
        onDestinationSelected: (i) => context.go(tabs[i].path),
        destinations: [
          for (final tab in tabs)
            NavigationDestination(
              icon: icon(tab, tab.icon),
              selectedIcon: icon(tab, tab.selectedIcon, color: AppColors.primary),
              label: tab.label(l10n),
            ),
        ],
      ),
    );
  }
}
