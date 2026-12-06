import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';

/// Patient reviews of the facility. Replying is a Growth/Premium feature.
class FacilityReviewsScreen extends StatefulWidget {
  const FacilityReviewsScreen({super.key});

  @override
  State<FacilityReviewsScreen> createState() => _FacilityReviewsScreenState();
}

class _FacilityReviewsScreenState extends State<FacilityReviewsScreen> {
  late Future<(List<FacilityReview>, FacilityWorkspace)> _future = _load();

  Future<(List<FacilityReview>, FacilityWorkspace)> _load() async {
    final repo = context.read<AppDependencies>().facilityOwner;
    return (await repo.reviews(), await repo.workspace());
  }

  Future<void> _reload() async {
    final f = _load();
    setState(() => _future = f);
    await f;
  }

  bool _canReply(FacilityWorkspace ws) {
    final plan = ws.subscription?.planId;
    return plan != null && plan != 'basic' && (ws.subscription?.active ?? false);
  }

  Future<void> _reply(int index, FacilityReview r, FacilityWorkspace ws) async {
    if (!_canReply(ws)) return _upsell();
    final ctrl = TextEditingController(text: r.reply);
    final text = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(c).bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Reply to ${r.author}', style: Theme.of(c).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text('"${r.text}"', style: const TextStyle(fontStyle: FontStyle.italic)),
          const SizedBox(height: 14),
          TextField(
            controller: ctrl,
            autofocus: true,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'Thank them, or explain what you changed'),
          ),
          const SizedBox(height: 8),
          const Text('Replies are public. Never share patient health details.', style: TextStyle(fontSize: 12)),
          const SizedBox(height: 14),
          FilledButton(onPressed: () => Navigator.pop(c, ctrl.text.trim()), child: const Text('Post reply')),
        ]),
      ),
    );
    if (text == null || text.isEmpty || !mounted) return;
    await context.read<AppDependencies>().facilityOwner.replyToReview(index, text);
    if (!mounted) return;
    showSnack(context, 'Reply posted');
    await _reload();
  }

  Future<void> _upsell() => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (c) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Icon(Icons.workspace_premium_rounded, color: AppColors.amber, size: 44),
              const SizedBox(height: 10),
              Text('Reply to reviews on Growth', textAlign: TextAlign.center, style: Theme.of(c).textTheme.titleLarge),
              const SizedBox(height: 6),
              const Text('Public replies show patients you listen. Growth also adds listing analytics and a photo gallery.', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  Navigator.pop(c);
                  context.push(Routes.facPlans).then((_) => _reload());
                },
                child: const Text('See plans'),
              ),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Reviews'), automaticallyImplyLeading: false),
        body: FutureBuilder<(List<FacilityReview>, FacilityWorkspace)>(
          future: _future,
          builder: (context, snap) {
            if (snap.hasError) {
              return EmptyState(icon: Icons.wifi_off_rounded, title: 'Could not load reviews', message: snap.error.toString());
            }
            if (!snap.hasData) return const SkeletonList(count: 4, height: 110);
            final (reviews, ws) = snap.data!;
            if (reviews.isEmpty) {
              return EmptyState(
                icon: Icons.reviews_outlined,
                title: ws.isLive ? 'No reviews yet' : 'Reviews start once you are live',
                message: 'Reviews come only from patients who visited through CareNear.',
              );
            }
            return RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  _Summary(reviews: reviews),
                  const SizedBox(height: 10),
                  const Text('Reviews come only from patients who visited through CareNear.', style: TextStyle(fontSize: 12.5)),
                  const SizedBox(height: 16),
                  for (var i = 0; i < reviews.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ReviewCard(review: reviews[i], locked: !_canReply(ws), onReply: () => _reply(i, reviews[i], ws)),
                    ),
                ],
              ),
            );
          },
        ),
      );
}

class _Summary extends StatelessWidget {
  const _Summary({required this.reviews});
  final List<FacilityReview> reviews;

  @override
  Widget build(BuildContext context) {
    final avg = reviews.fold<int>(0, (s, r) => s + r.stars) / reviews.length;
    return AppCard(
      child: Row(children: [
        Column(children: [
          Text(avg.toStringAsFixed(1), style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: AppColors.ink)),
          Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 1; i <= 5; i++) Icon(Icons.star_rounded, size: 16, color: i <= avg.round() ? AppColors.amber : AppColors.border),
          ]),
          const SizedBox(height: 2),
          Text('${reviews.length} reviews', style: const TextStyle(fontSize: 12)),
        ]),
        const SizedBox(width: 20),
        Expanded(
          child: Column(children: [
            for (var s = 5; s >= 1; s--)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(children: [
                  SizedBox(width: 14, child: Text('$s', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
                  const SizedBox(width: 6),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: reviews.where((r) => r.stars == s).length / reviews.length,
                        minHeight: 7,
                        color: AppColors.amber,
                        backgroundColor: AppColors.border,
                      ),
                    ),
                  ),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review, required this.locked, required this.onReply});
  final FacilityReview review;
  final bool locked;
  final VoidCallback onReply;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Avatar(name: review.author, size: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(review.author, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                Text(Fmt.relative(review.date), style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
              ]),
            ),
            for (var i = 1; i <= 5; i++) Icon(Icons.star_rounded, size: 16, color: i <= review.stars ? AppColors.amber : AppColors.border),
          ]),
          const SizedBox(height: 10),
          Text(review.text, style: const TextStyle(color: AppColors.ink, height: 1.4)),
          if (review.reply != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.mint.withValues(alpha: .5), borderRadius: BorderRadius.circular(12)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Your reply', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppColors.primaryDark)),
                const SizedBox(height: 3),
                Text(review.reply!, style: const TextStyle(color: AppColors.ink, fontSize: 13.5)),
              ]),
            ),
          ],
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onReply,
              icon: Icon(locked ? Icons.lock_rounded : Icons.reply_rounded, size: 18),
              label: Text(review.reply == null ? 'Reply' : 'Edit reply'),
            ),
          ),
        ]),
      );
}
