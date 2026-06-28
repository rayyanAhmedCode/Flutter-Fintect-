import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../theme.dart';
import '../../viewmodels/notification_viewmodel.dart';
import '../../widgets/glass_card.dart';

class NotificationsCenterView extends ConsumerStatefulWidget {
  const NotificationsCenterView({Key? key}) : super(key: key);

  @override
  ConsumerState<NotificationsCenterView> createState() => _NotificationsCenterViewState();
}

class _NotificationsCenterViewState extends ConsumerState<NotificationsCenterView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(notificationProvider.notifier).fetchNotifications();
    });
  }

  IconData _getNotificationIcon(String type) {
    switch (type.toLowerCase()) {
      case 'warning':
        return Icons.warning_amber_rounded;
      case 'success':
        return Icons.check_circle_outline;
      case 'goal':
        return Icons.emoji_events_outlined;
      case 'info':
      default:
        return Icons.info_outline;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type.toLowerCase()) {
      case 'warning':
        return LuminousTheme.error;
      case 'success':
        return LuminousTheme.success;
      case 'goal':
        return const Color(0xFFFFB4AB); // Coral / Gold
      case 'info':
      default:
        return LuminousTheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationProvider);

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Container(
        decoration: BoxDecoration(
          color: LuminousTheme.surfaceBase.withOpacity(0.9),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(32),
          ),
          border: Border(
            top: BorderSide(color: Colors.white.withOpacity(0.1), width: 1.5),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        height: MediaQuery.of(context).size.height * 0.8,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Notifications Center',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: LuminousTheme.secondaryText),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Dynamic List Feed
            Expanded(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator(color: LuminousTheme.primary))
                  : state.notifications.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: state.notifications.length,
                          itemBuilder: (context, index) {
                            final notification = state.notifications[index];
                            final color = _getNotificationColor(notification.type);

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: Dismissible(
                                key: Key(notification.id.toString()),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20.0),
                                  decoration: BoxDecoration(
                                    color: LuminousTheme.error.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(24.0),
                                  ),
                                  child: const Icon(Icons.delete_sweep_outlined, color: LuminousTheme.error),
                                ),
                                onDismissed: (direction) {
                                  ref
                                      .read(notificationProvider.notifier)
                                      .dismissNotification(notification.id);
                                },
                                child: GlassCard(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Status icon indicator
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: LuminousTheme.surfaceHigh,
                                          borderRadius: BorderRadius.circular(12),
                                          border: LuminousTheme.glassBorder,
                                        ),
                                        child: Icon(
                                          _getNotificationIcon(notification.type),
                                          color: color,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      // Message body
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              notification.title,
                                              style: GoogleFonts.plusJakartaSans(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                                color: Colors.white,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              notification.message,
                                              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                                color: LuminousTheme.secondaryText.withOpacity(0.7),
                                                height: 1.4,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              timeago(notification.createdAt),
                                              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                                color: LuminousTheme.secondaryText.withOpacity(0.3),
                                                fontSize: 10,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  // Visual timeago converter
  String timeago(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_off_outlined,
              size: 48,
              color: LuminousTheme.secondaryText.withOpacity(0.2),
            ),
            const SizedBox(height: 12),
            Text(
              'All Caught Up!',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                color: LuminousTheme.secondaryText.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'No new alerts or financial tips right now.',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: LuminousTheme.secondaryText.withOpacity(0.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
