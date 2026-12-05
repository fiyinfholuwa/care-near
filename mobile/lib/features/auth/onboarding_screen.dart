import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/router.dart';
import '../../app/session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import '../../data/mock/mock_data.dart';

class _Slide {
  const _Slide(this.image, this.title, this.body, this.icon);
  final String image;
  final String title;
  final String body;
  final IconData icon;
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  late final _slides = [
    _Slide(Img.pharmacy, 'Know what is close.\nKnow it is open.',
        'Pharmacies, hospitals, clinics and labs around you – with real walking time, hours and verified status.', Icons.near_me_rounded),
    _Slide(Img.telehealth, 'A doctor in\nyour pocket.',
        'Chat, audio or video call a licensed doctor in minutes. Works even on weak networks.', Icons.videocam_rounded),
    _Slide(Img.pills, 'From prescription\nto pharmacy.',
        'Get a digital prescription and see the 5 nearest open pharmacies that can fill it.', Icons.receipt_long_rounded),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await context.read<SessionController>().completeOnboarding();
    if (mounted) context.go(Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    final last = _page == _slides.length - 1;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: _slides.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => _SlideView(slide: _slides[i]),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _finish,
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                child: const Text('Skip'),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _slides.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: i == _page ? 26 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _page ? AppColors.primary : AppColors.border,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: last
                          ? _finish
                          : () => _controller.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOut),
                      child: Text(last ? 'Get started' : 'Next'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide});
  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: h * .52,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppImage(slide.image),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x66000000), Colors.transparent, Colors.white],
                    stops: [0, .55, 1],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(14)),
                child: Icon(slide.icon, color: AppColors.primary),
              ),
              const SizedBox(height: 18),
              Text(slide.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(height: 1.15)),
              const SizedBox(height: 12),
              Text(slide.body, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.inkSoft, height: 1.45)),
            ],
          ),
        ),
      ],
    );
  }
}
