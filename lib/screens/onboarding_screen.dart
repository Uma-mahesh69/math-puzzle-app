import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onFinish,
  });

  final Future<void> Function() onFinish;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _page = 0;

  static const _slides = [
    (
      icon: Icons.workspaces_outline,
      title: 'Four Mind Games, One Club',
      body:
          'Sharpen Logic (MathGrid), Speed (Ops Sprint), Patterns (Sequence Lab), and Memory (Echo Grid) in crisp 1–4 minute sessions.',
      note: 'Zero subscriptions, zero mid-game ads, 100% offline playable.',
    ),
    (
      icon: Icons.today_rounded,
      title: 'The 5-Minute Daily Triad',
      body:
          'Every day at 00:00 UTC brings a shared 3-stage workout: fast warm-up, pattern or memory challenge, and a uniquely verified MathGrid.',
      note: 'Build your streak, earn XP ranks, and calibrate your 4-skill profile.',
    ),
    (
      icon: Icons.group_outlined,
      title: 'Fair Async Friend Duels',
      body:
          'Share a deterministic Challenge Code (MF1-...) from any run so friends play the exact same offline puzzles and compare scores.',
      note: 'All progress stays locally on your device. No account needed.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget _buildFourPillarPreview(AppColors colors) {
    Widget tile(IconData icon, String title, String pillar, Color ink, Color fill) {
      return Container(
        width: 126,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: ink),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
            Text(
              pillar,
              style: TextStyle(fontSize: 11, color: colors.secondaryInk),
            ),
          ],
        ),
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: [
        tile(Icons.grid_4x4_rounded, 'MathGrid', 'Logic', colors.logicInk,
            colors.logicFill),
        tile(Icons.bolt_rounded, 'Ops Sprint', 'Speed', colors.speedInk,
            colors.speedFill),
        tile(Icons.auto_graph_rounded, 'Sequence Lab', 'Patterns',
            colors.patternInk, colors.patternFill),
        tile(Icons.memory_rounded, 'Echo Grid', 'Memory', colors.memoryInk,
            colors.memoryFill),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isLast = _page == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: widget.onFinish,
                child: const Text('Skip'),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 16),
                        if (index == 0)
                          _buildFourPillarPreview(colors)
                        else
                          Container(
                            width: 92,
                            height: 92,
                            decoration: BoxDecoration(
                              color: colors.accentSoft,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Icon(
                              slide.icon,
                              size: 46,
                              color: colors.accent,
                            ),
                          ),
                        const SizedBox(height: 24),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          slide.body,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(height: 1.45),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: colors.border),
                          ),
                          child: Text(
                            slide.note,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: colors.secondaryInk,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      for (var i = 0; i < _slides.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.only(right: 8),
                          width: _page == i ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _page == i ? colors.accent : colors.border,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                    ],
                  ),
                  FilledButton(
                    onPressed: () {
                      if (isLast) {
                        widget.onFinish();
                      } else {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOut,
                        );
                      }
                    },
                    child: Text(isLast ? 'Start Playing' : 'Next'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
