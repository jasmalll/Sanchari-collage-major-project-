import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../widgets/async_states.dart';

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
        skipLoadingOnReload: true,
        loading: () => const ContentColumn(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: SanchariShimmerSkeleton.tiles(),
          ),
        ),
        error: (e, _) => LoadFailure(
          error: e,
          fallback: 'Could not load notifications. Check your connection.',
          onRetry: () => ref.invalidate(notificationsProvider),
        ),
        data: (list) => list.isEmpty
            ? const SanchariEmptyState(
                icon: Icons.notifications_none,
                title: 'No notifications',
                subtitle: 'Updates about your trips will appear here.',
              )
            : ContentColumn(
                child: RefreshIndicator(
                  onRefresh: () => ref.refresh(notificationsProvider.future),
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, i) {
                      final n = list[i];
                      final tile = _NotificationTile(
                        n,
                        onRead: () => _mark(context, ref, (r) => r.markAsRead(n.id)),
                      );
                      return SanchariFadeSlideIn(key: ValueKey(n.id), index: i, child: tile);
                    },
                  ),
                ),
              ),
      ),
    );
  }
}

IconData _iconFor(String? type) {
  final t = (type ?? '').toLowerCase();
  if (t.contains('payment') || t.contains('refund')) return Icons.payments_outlined;
  if (t.contains('booking') || t.contains('trip')) return Icons.luggage_outlined;
  return Icons.notifications_outlined;
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile(this.n, {required this.onRead});

  final AppNotification n;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = MaterialLocalizations.of(context);
    final local = n.createdAt.toLocal();
    final when = '${l10n.formatMediumDate(local)}, ${l10n.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
    final unread = !n.isRead;
    return Semantics(
      container: true,
      label: '${unread ? 'Unread. ' : ''}${n.title}. ${n.body}. $when',
      onTap: unread ? onRead : null,
      onTapHint: unread ? 'Mark as read' : null,
      excludeSemantics: true,
      child: Card(
        color: unread
            ? Color.alphaBlend(scheme.primary.withValues(alpha: 0.10), theme.cardTheme.color ?? scheme.surface)
            : null,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: unread ? onRead : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpacing.touch),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.md,
                children: [
                  Icon(_iconFor(n.type), color: unread ? scheme.primary : scheme.onSurfaceVariant),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.xs,
                      children: [
                        Text(
                          n.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 16,
                            fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        Text(n.body, style: theme.textTheme.bodyMedium),
                        Text(
                          when,
                          style: AppTypography.tabular(theme.textTheme.bodySmall)
                              .copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  if (unread)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Icon(Icons.circle, key: ValueKey('unread-${n.id}'), size: 10, color: scheme.primary),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
