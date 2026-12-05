import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static (IconData, Color) _style(NotificationKind k) => switch (k) {
        NotificationKind.appointment => (Icons.event_rounded, AppColors.primary),
        NotificationKind.prescription => (Icons.receipt_long_rounded, AppColors.info),
        NotificationKind.payment => (Icons.payments_rounded, AppColors.success),
        NotificationKind.safety => (Icons.health_and_safety_rounded, AppColors.emergency),
        NotificationKind.system => (Icons.campaign_rounded, AppColors.amber),
      };

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Notifications')),
        body: AsyncView<List<AppNotification>>(
          load: () => context.read<AppDependencies>().profile.notifications(),
          loading: const SkeletonList(count: 4, height: 80),
          builder: (context, list, reload) {
            if (list.isEmpty) {
              return const EmptyState(icon: Icons.notifications_off_rounded, title: "You're all caught up");
            }
            return RefreshIndicator(
              onRefresh: () async => reload(),
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final n = list[i];
                  final (icon, color) = _style(n.kind);
                  return AppCard(
                    color: n.isRead ? null : AppColors.mint.withValues(alpha: .35),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(backgroundColor: color.withValues(alpha: .12), child: Icon(icon, color: color, size: 20)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Expanded(
                                  child: Text(n.title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                                ),
                                Text(Fmt.relative(n.createdAt), style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
                              ]),
                              const SizedBox(height: 3),
                              Text(n.body, style: const TextStyle(fontSize: 13)),
                            ],
                          ),
                        ),
                        if (!n.isRead)
                          Container(
                            margin: const EdgeInsets.only(left: 8, top: 6),
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                          ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      );
}
