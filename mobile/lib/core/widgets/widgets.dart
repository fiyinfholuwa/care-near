import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../data/models/models.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';

// ------------------------------------------------------------------ Images

/// Network image with a soft placeholder and an offline-safe fallback.
class AppImage extends StatelessWidget {
  const AppImage(this.url, {super.key, this.width, this.height, this.radius = 0, this.fit = BoxFit.cover, this.fallbackIcon = Icons.image_rounded});

  final String? url;
  final double? width;
  final double? height;
  final double radius;
  final BoxFit fit;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: width,
      height: height,
      color: AppColors.mint,
      alignment: Alignment.center,
      child: Icon(fallbackIcon, color: AppColors.primary.withValues(alpha: .5)),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url == null || url!.isEmpty
          ? fallback
          : CachedNetworkImage(
              imageUrl: url!,
              width: width,
              height: height,
              fit: fit,
              fadeInDuration: const Duration(milliseconds: 200),
              placeholder: (_, _) => Container(width: width, height: height, color: AppColors.border.withValues(alpha: .5)),
              errorWidget: (_, _, _) => fallback,
            ),
    );
  }
}

class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.url, this.size = 44, this.online});
  final String name;
  final String? url;
  final double size;
  final bool? online;

  @override
  Widget build(BuildContext context) {
    final initials = Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(color: AppColors.mint, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(Fmt.initials(name),
          style: TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w800, fontSize: size * .36)),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipOval(
          child: url == null
              ? initials
              : CachedNetworkImage(
                  imageUrl: url!,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => initials,
                  errorWidget: (_, _, _) => initials,
                ),
        ),
        if (online != null)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * .28,
              height: size * .28,
              decoration: BoxDecoration(
                color: online! ? AppColors.success : AppColors.muted,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

// ------------------------------------------------------------------ Badges & pills

class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, this.color = AppColors.primary, this.icon, this.filled = false, this.dense = false});
  final String label;
  final Color color;
  final IconData? icon;
  final bool filled;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : color;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: dense ? 7 : 10, vertical: dense ? 3 : 5),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: dense ? 12 : 14, color: fg), const SizedBox(width: 4)],
          Text(label, style: TextStyle(color: fg, fontSize: dense ? 11 : 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge(this.status, {super.key, this.dense = true});
  final VerificationStatus status;
  final bool dense;

  @override
  Widget build(BuildContext context) => switch (status) {
        VerificationStatus.verified => Pill('Verified', icon: Icons.verified_rounded, color: AppColors.primary, dense: dense),
        VerificationStatus.pending => Pill('Pending check', icon: Icons.hourglass_top_rounded, color: AppColors.amber, dense: dense),
        VerificationStatus.unverified => Pill('Unverified', icon: Icons.help_outline_rounded, color: AppColors.muted, dense: dense),
        VerificationStatus.suspended => Pill('Suspended', icon: Icons.block_rounded, color: AppColors.emergency, dense: dense),
      };
}

class OpenStatusText extends StatelessWidget {
  const OpenStatusText(this.state, {super.key});
  final OpenState state;

  @override
  Widget build(BuildContext context) {
    final String text;
    if (state.is24h) {
      text = 'Open 24 hours';
    } else if (state.isOpen) {
      text = state.closesAtMinute == null ? 'Open now' : 'Open until ${Fmt.clock(state.closesAtMinute!)}';
    } else {
      text = state.opensAtMinute == null ? 'Closed today' : 'Closed · opens ${Fmt.clock(state.opensAtMinute!)}';
    }
    return Text(
      text,
      style: TextStyle(
        color: state.isOpen ? AppColors.success : AppColors.emergency,
        fontWeight: FontWeight.w700,
        fontSize: 12.5,
      ),
    );
  }
}

class RatingRow extends StatelessWidget {
  const RatingRow({super.key, required this.rating, this.count});
  final double rating;
  final int? count;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 16, color: AppColors.amber),
          const SizedBox(width: 2),
          Text(rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.ink)),
          if (count != null) Text(' ($count)', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        ],
      );
}

// ------------------------------------------------------------------ Layout helpers

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
            if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
          ],
        ),
      );
}

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(16), this.color});
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) => Card(
        color: color,
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      );
}

class InfoBanner extends StatelessWidget {
  const InfoBanner({super.key, required this.text, this.icon = Icons.info_outline_rounded, this.color = AppColors.info, this.action});
  final String text;
  final IconData icon;
  final Color color;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: .25)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: TextStyle(color: AppColors.ink.withValues(alpha: .85), fontSize: 13, height: 1.35))),
            ?action,
          ],
        ),
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.message, this.action});
  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: const BoxDecoration(color: AppColors.mint, shape: BoxShape.circle),
                child: Icon(icon, size: 34, color: AppColors.primary),
              ),
              const SizedBox(height: 16),
              Text(title, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
              if (message != null) ...[
                const SizedBox(height: 6),
                Text(message!, textAlign: TextAlign.center),
              ],
              if (action != null) ...[const SizedBox(height: 16), action!],
            ],
          ),
        ),
      );
}

/// Renders a [Future] with consistent loading and error states and retry.
class AsyncView<T> extends StatefulWidget {
  const AsyncView({super.key, required this.load, required this.builder, this.loading});
  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data, VoidCallback reload) builder;
  final Widget? loading;

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  late Future<T> _future = widget.load();

  void _reload() => setState(() => _future = widget.load());

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
        future: _future,
        builder: (context, snap) {
          if (snap.hasError) {
            return EmptyState(
              icon: Icons.wifi_off_rounded,
              title: 'Could not load this',
              message: snap.error.toString(),
              action: FilledButton.tonal(onPressed: _reload, child: const Text('Try again')),
            );
          }
          if (!snap.hasData) {
            return widget.loading ?? const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()));
          }
          return widget.builder(context, snap.data as T, _reload);
        },
      );
}

/// Grey shimmer-free skeleton blocks for list loading states.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 4, this.height = 92});
  final int count;
  final double height;

  @override
  Widget build(BuildContext context) => ListView.separated(
        padding: const EdgeInsets.all(16),
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: count,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, _) => Container(
          height: height,
          decoration: BoxDecoration(color: AppColors.border.withValues(alpha: .55), borderRadius: BorderRadius.circular(18)),
        ),
      );
}

class LoadingButton extends StatelessWidget {
  const LoadingButton({super.key, required this.label, required this.onPressed, this.loading = false, this.icon, this.color});
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) => FilledButton(
        style: color == null ? null : FilledButton.styleFrom(backgroundColor: color),
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
                  Text(label),
                ],
              ),
      );
}

void showSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? AppColors.emergency : AppColors.ink,
    ));
}
