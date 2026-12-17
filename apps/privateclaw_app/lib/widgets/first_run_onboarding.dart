import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';

/// First-launch tour: three pages, one idea each, a single primary action.
///
/// Shown once before the pairing screen (persisted by the caller through
/// [onFinished]); the caller may re-open it later from the first-run empty
/// state. The layout is tuned for the default 800x600 window and scales up
/// to wider ones without stretching past a readable column.
class FirstRunOnboarding extends StatefulWidget {
  const FirstRunOnboarding({
    required this.onFinished,
    required this.onOpenWebsite,
    super.key,
  });

  /// Called when the user finishes the last page or skips the tour.
  final VoidCallback onFinished;

  /// Opens the PrivateClaw website (desktop component download).
  final VoidCallback onOpenWebsite;

  /// Number of pages in the tour.
  static const int pageCount = 3;

  @override
  State<FirstRunOnboarding> createState() => _FirstRunOnboardingState();
}

class _FirstRunOnboardingState extends State<FirstRunOnboarding> {
  int _pageIndex = 0;

  bool get _isLastPage => _pageIndex >= FirstRunOnboarding.pageCount - 1;

  void _goTo(int index) {
    final int clamped = index.clamp(0, FirstRunOnboarding.pageCount - 1);
    if (clamped == _pageIndex) {
      return;
    }
    setState(() => _pageIndex = clamped);
  }

  void _next() {
    if (_isLastPage) {
      widget.onFinished();
      return;
    }
    _goTo(_pageIndex + 1);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final List<_OnboardingPage> pages = _buildPages(l10n);

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.enter): _next,
        const SingleActivator(LogicalKeyboardKey.space): _next,
        const SingleActivator(LogicalKeyboardKey.arrowRight): _next,
        // Escape leaves the tour the same way Skip does (handy when it was
        // re-opened from the Help menu over a live chat).
        const SingleActivator(LogicalKeyboardKey.escape): () => widget.onFinished(),
        if (_pageIndex > 0)
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
              _goTo(_pageIndex - 1),
      },
      child: Focus(
        autofocus: true,
        child: DecoratedBox(
          key: const ValueKey<String>('first-run-onboarding'),
          decoration: BoxDecoration(
            color: colors.surface,
            gradient: RadialGradient(
              center: const Alignment(-0.7, -0.9),
              radius: 1.3,
              colors: <Color>[
                colors.primary.withValues(alpha: 0.10),
                colors.primary.withValues(alpha: 0.02),
                colors.surface.withValues(alpha: 0),
              ],
              stops: const <double>[0, 0.55, 1],
            ),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 20, 32, 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Expanded(
                      child: Semantics(
                        label: l10n.onboardingStepLabel(
                          (_pageIndex + 1).toString(),
                          FirstRunOnboarding.pageCount.toString(),
                        ),
                        child: LayoutBuilder(
                          builder: (
                            BuildContext context,
                            BoxConstraints constraints,
                          ) {
                            return SingleChildScrollView(
                              // Centres the page when it fits, scrolls when
                              // the window is too short (e.g. with large
                              // accessibility text) instead of overflowing.
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: constraints.maxHeight,
                                ),
                                child: Center(
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 280),
                                    switchInCurve: Curves.easeOutCubic,
                                    switchOutCurve: Curves.easeInCubic,
                                    transitionBuilder: (
                                      Widget child,
                                      Animation<double> animation,
                                    ) {
                                      final Animation<double> curved =
                                          CurvedAnimation(
                                            parent: animation,
                                            curve: Curves.easeOutCubic,
                                          );
                                      return FadeTransition(
                                        opacity: curved,
                                        child: SlideTransition(
                                          position: Tween<Offset>(
                                            begin: const Offset(0, 0.06),
                                            end: Offset.zero,
                                          ).animate(curved),
                                          child: child,
                                        ),
                                      );
                                    },
                                    child: _PageView(
                                      key: ValueKey<int>(_pageIndex),
                                      page: pages[_pageIndex],
                                      colors: colors,
                                      theme: theme,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildFooter(l10n, theme, colors),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(
    AppLocalizations l10n,
    ThemeData theme,
    ColorScheme colors,
  ) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: _isLastPage
                ? const SizedBox(height: 40)
                : TextButton(
                    key: const ValueKey<String>('onboarding-skip'),
                    onPressed: widget.onFinished,
                    child: Text(l10n.onboardingSkip),
                  ),
          ),
        ),
        _PageDots(
          count: FirstRunOnboarding.pageCount,
          current: _pageIndex,
          color: colors.primary,
          inactiveColor: colors.outlineVariant,
        ),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              key: ValueKey<String>(
                _isLastPage ? 'onboarding-finish' : 'onboarding-next',
              ),
              onPressed: _next,
              child: Text(
                _isLastPage ? l10n.onboardingGetStarted : l10n.onboardingContinue,
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<_OnboardingPage> _buildPages(AppLocalizations l10n) {
    return <_OnboardingPage>[
      _OnboardingPage(
        key: const ValueKey<String>('onboarding-page-0'),
        title: l10n.onboardingPage1Title,
        body: l10n.onboardingPage1Body,
        illustration: const _ChatIllustration(),
      ),
      _OnboardingPage(
        key: const ValueKey<String>('onboarding-page-1'),
        title: l10n.onboardingPage2Title,
        body: l10n.onboardingPage2Body,
        illustration: const _InviteIllustration(),
        secondaryAction: _SecondaryAction(
          key: const ValueKey<String>('onboarding-get-privateclaw'),
          label: l10n.getPrivateClawButton,
          onPressed: widget.onOpenWebsite,
        ),
      ),
      _OnboardingPage(
        key: const ValueKey<String>('onboarding-page-2'),
        title: l10n.onboardingPage3Title,
        body: l10n.onboardingPage3Body,
        illustration: const _ShieldIllustration(),
        points: <String>[
          l10n.onboardingPointNoAccount,
          l10n.onboardingPointEncrypted,
          l10n.onboardingPointOpenSource,
        ],
      ),
    ];
  }
}

class _OnboardingPage {
  const _OnboardingPage({
    required this.key,
    required this.title,
    required this.body,
    required this.illustration,
    this.points,
    this.secondaryAction,
  });

  final Key key;
  final String title;
  final String body;
  final Widget illustration;
  final List<String>? points;
  final _SecondaryAction? secondaryAction;
}

class _SecondaryAction {
  const _SecondaryAction({
    required this.key,
    required this.label,
    required this.onPressed,
  });

  final Key key;
  final String label;
  final VoidCallback onPressed;
}

class _PageView extends StatelessWidget {
  const _PageView({
    required this.page,
    required this.colors,
    required this.theme,
    super.key,
  });

  final _OnboardingPage page;
  final ColorScheme colors;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final List<String>? points = page.points;
    return Column(
      key: page.key,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        SizedBox(height: 200, child: page.illustration),
        const SizedBox(height: 28),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Text(
            page.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              height: 1.15,
              color: colors.onSurface,
            ),
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            page.body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ),
        if (page.secondaryAction case final _SecondaryAction action) ...<Widget>[
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            key: action.key,
            onPressed: action.onPressed,
            icon: const Icon(Icons.open_in_new, size: 16),
            label: Text(action.label),
          ),
        ],
        if (points != null) ...<Widget>[
          const SizedBox(height: 20),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final String point in points)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            point,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({
    required this.count,
    required this.current,
    required this.color,
    required this.inactiveColor,
  });

  final int count;
  final int current;
  final Color color;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < count; i += 1) ...<Widget>[
          if (i > 0) const SizedBox(width: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            width: i == current ? 18 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == current ? color : inactiveColor,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ],
    );
  }
}

/// Page 1: two chat bubbles with a lock badge.
class _ChatIllustration extends StatelessWidget {
  const _ChatIllustration();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Center(
      child: SizedBox(
        width: 280,
        height: 200,
        child: Stack(
          children: <Widget>[
            Positioned(
              left: 20,
              top: 22,
              child: _Bubble(
                width: 184,
                height: 96,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.circular(28)),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[colors.primary, colors.primary.withValues(alpha: 0.78)],
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: colors.primary.withValues(alpha: 0.28),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                lines: const <double>[0.72, 0.9, 0.5],
                lineColor: Colors.white.withValues(alpha: 0.85),
              ),
            ),
            Positioned(
              right: 18,
              bottom: 18,
              child: _Bubble(
                width: 156,
                height: 72,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: const BorderRadius.all(Radius.circular(24)),
                ),
                lines: const <double>[0.85, 0.55],
                lineColor: colors.onSurfaceVariant.withValues(alpha: 0.45),
              ),
            ),
            Positioned(
              left: 168,
              top: 8,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.surface, width: 4),
                ),
                child: Icon(Icons.lock_rounded, size: 26, color: colors.onSecondaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.width,
    required this.height,
    required this.decoration,
    required this.lines,
    required this.lineColor,
  });

  final double width;
  final double height;
  final BoxDecoration decoration;
  final List<double> lines;
  final Color lineColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: decoration,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int i = 0; i < lines.length; i += 1) ...<Widget>[
            if (i > 0) const SizedBox(height: 10),
            FractionallySizedBox(
              widthFactor: lines[i],
              child: Container(
                height: 9,
                decoration: BoxDecoration(
                  color: lineColor,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Page 2: a stylised one-time QR invite with a scan line.
class _InviteIllustration extends StatelessWidget {
  const _InviteIllustration();

  static const List<int> _pattern = <int>[
    1, 1, 1, 0, 1, 0, 1, 1, 1, //
    1, 0, 1, 1, 0, 1, 1, 0, 1,
    1, 1, 1, 0, 1, 1, 1, 1, 1,
    0, 1, 0, 1, 0, 1, 0, 1, 0,
    1, 0, 1, 0, 1, 0, 1, 0, 1,
    0, 1, 1, 1, 0, 1, 0, 1, 1,
    1, 1, 1, 0, 1, 0, 1, 0, 1,
    1, 0, 1, 1, 0, 1, 0, 1, 0,
    1, 1, 1, 1, 1, 0, 1, 1, 1,
  ];

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Center(
      child: Container(
        width: 192,
        height: 192,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.all(Radius.circular(32)),
          border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.6)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.14),
              blurRadius: 32,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Stack(
          children: <Widget>[
            GridView.builder(
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 9,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: _pattern.length,
              itemBuilder: (BuildContext context, int index) {
                final bool on = _pattern[index] == 1;
                return DecoratedBox(
                  decoration: BoxDecoration(
                    color: on ? colors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(2.5),
                  ),
                );
              },
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 80,
              child: IgnorePointer(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[
                        colors.primary.withValues(alpha: 0),
                        colors.primary,
                        colors.primary.withValues(alpha: 0),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: colors.primary.withValues(alpha: 0.5),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Page 3: a shield with a lock.
class _ShieldIllustration extends StatelessWidget {
  const _ShieldIllustration();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Center(
      child: SizedBox(
        width: 220,
        height: 200,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Container(
              width: 176,
              height: 176,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.primaryContainer.withValues(alpha: 0.45),
              ),
            ),
            Icon(Icons.shield_rounded, size: 168, color: colors.primary),
            Container(
              width: 66,
              height: 66,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: colors.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.lock_rounded, size: 30, color: colors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
