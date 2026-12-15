import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/session.dart';
import '../data/notification_repository.dart';
import '../domain/app_notification.dart';

/// Only the uid: other session changes must not restart the streams.
String? _uid(Ref ref) => ref.watch(sessionProvider.select((s) => s.authUser?.uid));

/// My notifications, newest first, live.
final notificationsProvider = StreamProvider<List<AppNotification>>((ref) {
  final uid = _uid(ref);
  if (uid == null) return Stream.value(const []);
  return ref.watch(notificationRepositoryProvider).watchAll(uid);
});

/// How many are unread, live (the badge on the Notifications tab).
final unreadCountProvider = StreamProvider<int>((ref) {
  final uid = _uid(ref);
  if (uid == null) return Stream.value(0);
  return ref.watch(notificationRepositoryProvider).watchUnreadCount(uid);
});
