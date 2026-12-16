import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  Future<void> _mark(BuildContext context, WidgetRef ref,
      Future<void> Function(NotificationRepository) write) async {
    try {
      await write(ref.read(notificationRepositoryProvider));
      if (context.mounted) ref.invalidate(notificationsProvider);
    } catch (_) {
      if (context.mounted) {
        SanchariToast.error(context, 'Could not mark as read. Try again.');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    final items = notifications.valueOrNull ?? const <AppNotification>[];
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (items.any((n) => !n.isRead))
            TextButton(
              onPressed: () => _mark(
                  context, ref, (r) => r.markAllAsRead(items.first.userId)),
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: notifications.when(
        loading: () => const SanchariShimmerSkeleton.list(),
        error: (_, _) => SanchariErrorState(
          message: 'Could not load notifications. Check your connection.',
          onRetry: () => ref.invalidate(notificationsProvider),
        ),
        data: (list) => list.isEmpty
            ? const SanchariEmptyState(
                icon: Icons.notifications_none,
                title: 'No notifications',
                subtitle: 'Updates about your trips will appear here.',
              )
            : RefreshIndicator(
                onRefresh: () => ref.refresh(notificationsProvider.future),
                child: ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final n = list[i];
                    return ListTile(
                      tileColor: n.isRead ? null : scheme.primaryContainer,
                      title: Text(n.title),
                      subtitle: Text(
                          '${n.body}\n${MaterialLocalizations.of(context).formatMediumDate(n.createdAt.toLocal())}'),
                      trailing: n.isRead
                          ? null
                          : Icon(Icons.circle,
                              key: ValueKey('unread-${n.id}'),
                              size: 10,
                              color: scheme.primary),
                      onTap: n.isRead
                          ? null
                          : () =>
                              _mark(context, ref, (r) => r.markAsRead(n.id)),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
