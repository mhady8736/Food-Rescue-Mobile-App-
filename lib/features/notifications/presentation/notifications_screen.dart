import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/form_message.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../auth/application/session.dart';
import '../../reservations/presentation/reservation_labels.dart';
import '../application/notification_providers.dart';
import '../data/notification_repository.dart';
import '../domain/app_notification.dart';

/// Notifications tab: newest first, unread highlighted, live. Tapping one marks it read
/// and opens its reservation (or donation).
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  Future<void> _markAll(BuildContext context, WidgetRef ref) async {
    final uid = ref.read(sessionProvider).authUser?.uid;
    if (uid == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      await ref.read(notificationRepositoryProvider).markAllRead(uid);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(friendlyError(l10n, e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final list = ref.watch(notificationsProvider);
    final unread = ref.watch(unreadCountProvider).value ?? 0;

    Future<void> refresh() async {
      ref.invalidate(notificationsProvider);
      await ref.read(notificationsProvider.future).catchError((_) => <AppNotification>[]);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: [
          if (unread > 0)
            TextButton.icon(
              onPressed: () => _markAll(context, ref),
              icon: const Icon(Icons.done_all),
              label: Text(l10n.markAllRead),
            ),
        ],
      ),
      body: switch (list) {
        AsyncData(:final value) when value.isEmpty => RefreshIndicator(
          onRefresh: refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(32, 80, 32, 32),
            children: [
              const Icon(Icons.notifications_none_outlined, size: 56, color: AppColors.secondary),
              const SizedBox(height: 16),
              Text(l10n.notificationsEmptyTitle, textAlign: TextAlign.center, style: text.titleMedium),
              const SizedBox(height: 8),
              Text(
                l10n.notificationsEmptyText,
                textAlign: TextAlign.center,
                style: text.bodyMedium!.copyWith(color: AppColors.muted),
              ),
            ],
          ),
        ),
        AsyncData(:final value) => RefreshIndicator(
          onRefresh: refresh,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: value.length + 1,
            separatorBuilder: (_, i) => i == 0 ? const SizedBox.shrink() : const Divider(height: 1),
            itemBuilder: (context, i) {
              if (i == 0) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Text(
                    unread > 0 ? l10n.unreadCount(unread) : l10n.allCaughtUp,
                    style: text.labelLarge!.copyWith(color: AppColors.muted),
                  ),
                );
              }
              return _NotificationTile(notification: value[i - 1]);
            },
          ),
        ),
        AsyncError(:final error) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            FormMessage(friendlyError(l10n, error)),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: refresh, child: Text(l10n.retry)),
          ],
        ),
        _ => const SkeletonList(count: 6, cardHeight: 84),
      },
    );
  }
}

/// One notification. A tap marks it as read and opens what it is about.
class _NotificationTile extends ConsumerWidget {
  const _NotificationTile({required this.notification});

  final AppNotification notification;

  IconData get _icon => switch (notification.type) {
    NotificationType.reservationCreated => Icons.bookmark_added_outlined,
    NotificationType.reservationConfirmed => Icons.verified_outlined,
    NotificationType.reservationCompleted => Icons.task_alt,
    NotificationType.reservationCancelled => Icons.event_busy_outlined,
    NotificationType.reviewReceived => Icons.star_outline,
    NotificationType.donationRemoved || NotificationType.reservationRemoved => Icons.admin_panel_settings_outlined,
    NotificationType.donationNearby => Icons.near_me_outlined,
  };

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final n = notification;
    if (!n.isRead) {
      // Don't wait: the page opens at once, the dot disappears when the write is done.
      ref.read(notificationRepositoryProvider).markRead(n.id).catchError((Object _) {
        // Not fatal: the notification only stays unread.
      });
    }
    if (n.reservationId != null) {
      await context.push(AppRoutes.reservation(n.reservationId!));
    } else if (n.donationId != null) {
      await context.push(AppRoutes.donation(n.donationId!));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final n = notification;
    final unread = !n.isRead;

    return Semantics(
      label: unread ? l10n.unreadLabel : null,
      child: Material(
        color: unread ? AppColors.mint.withValues(alpha: 0.35) : Colors.transparent,
        child: InkWell(
          onTap: () => _open(context, ref),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: unread ? AppColors.mint : AppColors.surface,
                  child: Icon(_icon, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.notificationText(n),
                        style: text.bodyMedium!.copyWith(fontWeight: unread ? FontWeight.w600 : FontWeight.w400),
                      ),
                      if (n.createdAt != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          l10n.timeAgo(n.createdAt!, DateTime.now()),
                          style: text.bodySmall!.copyWith(color: AppColors.muted),
                        ),
                      ],
                    ],
                  ),
                ),
                if (unread) ...[
                  const SizedBox(width: 8),
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
