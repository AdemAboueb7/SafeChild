import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../l10n/app_localizations.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onFinish});

  final VoidCallback onFinish;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  static const List<_OnboardingPageTemplate> _templates = [
    _OnboardingPageTemplate(image: AppAssets.onbTeddyFamily, page: _OnbPage.one),
    _OnboardingPageTemplate(image: AppAssets.onbHowItWorks, page: _OnbPage.two),
    _OnboardingPageTemplate(image: AppAssets.onbScreens, page: _OnbPage.three),
    _OnboardingPageTemplate(image: AppAssets.onbPrivacy, page: _OnbPage.four),
  ];

  static ({String title, String body}) _texts(
      AppLocalizations l10n, _OnbPage page) {
    switch (page) {
      case _OnbPage.one:
        return (title: l10n.onbTitle1, body: l10n.onbBody1);
      case _OnbPage.two:
        return (title: l10n.onbTitle2, body: l10n.onbBody2);
      case _OnbPage.three:
        return (title: l10n.onbTitle3, body: l10n.onbBody3);
      case _OnbPage.four:
        return (title: l10n.onbTitle4, body: l10n.onbBody4);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_index < _templates.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onFinish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = _templates.map((t) {
      final texts = _texts(l10n, t.page);
      return _OnboardingPageData(
        image: t.image,
        title: texts.title,
        body: texts.body,
      );
    }).toList();
    final bool isLast = _index == pages.length - 1;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: widget.onFinish,
                  child: Text(
                    l10n.onboardingSkip,
                    style: TextStyle(
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: pages.length,
                  onPageChanged: (int i) {
                    setState(() => _index = i);
                  },
                  itemBuilder: (BuildContext context, int i) {
                    return _OnboardingPage(data: pages[i]);
                  },
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(pages.length, (int i) {
                  final bool active = i == _index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: active ? 22 : 8,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _next,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppTokens.buttonRadiusPill,
                        ),
                      ),
                    ),
                    child: Text(
                      isLast ? l10n.onboardingFinish : l10n.onboardingNext,
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.image,
    required this.title,
    required this.body,
  });

  final String image;
  final String title;
  final String body;
}

class _OnboardingPageTemplate {
  const _OnboardingPageTemplate({
    required this.image,
    required this.page,
  });

  final String image;
  final _OnbPage page;
}

enum _OnbPage { one, two, three, four }

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data});

  final _OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 220,
            child: Image.asset(
              data.image,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            data.title,
            style: AppTokens.titleStyle.copyWith(
              fontSize: 24,
              color: AppColors.primary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            data.body,
            style: AppTokens.bodyStyle.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

