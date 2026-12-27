import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/constants/assets.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/settings_provider.dart';
import '../../shared/widgets/kira_widgets.dart';
import '../../shared/widgets/ornaments.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 3-page onboarding with full-bleed premium photography.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _bgAssets = [
    AppAssets.onboarding1,
    AppAssets.onboarding2,
    AppAssets.onboarding3,
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(settingsProvider.notifier).setOnboarded(true);
    if (mounted) context.go('/location-setup');
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;

    final titles = [s.onboardingTitle1, s.onboardingTitle2, s.onboardingTitle3];
    final bodies = [s.onboardingBody1, s.onboardingBody2, s.onboardingBody3];
    final isLast = _page == 2;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-bleed background synced with the current page.
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 600),
            // The default layout shrinks the photo to its own ratio.
            layoutBuilder: (current, previous) =>
                Stack(fit: StackFit.expand, children: [...previous, ?current]),
            child: Image.asset(
              _bgAssets[_page],
              key: ValueKey(_page),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => DecoratedBox(
                decoration: BoxDecoration(color: scheme.surface),
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.25, 1.0],
                colors: [Colors.transparent, Color(0xCC06131D)],
              ),
            ),
          ),
          Positioned.fill(
            child: GirihPattern(
              color: AppColors.gold.withValues(alpha: 0.35),
              tile: 68,
              fade: const LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                stops: [0, 0.5],
                colors: [Colors.white, Colors.transparent],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppInsets.s, right: AppInsets.xl),
                    child: TextButton(
                      onPressed: _finish,
                      child: Text(
                        s.skip,
                        style: AppStyles.body(
                          context,
                          14,
                          w: FontWeight.w600,
                          color: AppColors.ivory,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: 3,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (context, i) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppInsets.xxxl),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const OrnamentDivider(width: 140, color: AppColors.gold),
                          const SizedBox(height: AppInsets.l),
                          Text(
                            titles[i],
                            style: AppStyles.display(
                              context,
                              34,
                              w: FontWeight.w700,
                            ).copyWith(color: AppColors.ivory, height: 1.15),
                          ),
                          const SizedBox(height: AppInsets.l),
                          Text(
                            bodies[i],
                            style: AppStyles.body(
                              context,
                              15,
                              h: 1.6,
                              color: AppColors.ivory.withValues(alpha: 0.85),
                            ),
                          ),
                          const SizedBox(height: AppInsets.xxxl),
                        ],
                      ),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (i) {
                    final active = i == _page;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: active ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: active ? AppColors.gold : AppColors.ivory.withValues(alpha: 0.38),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppInsets.xxl),
                  child: GoldButton(
                    label: isLast ? s.onboardingStart : s.onboardingNext,
                    expanded: true,
                    onTap: () {
                      if (isLast) {
                        _finish();
                      } else {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeOutCubic,
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
