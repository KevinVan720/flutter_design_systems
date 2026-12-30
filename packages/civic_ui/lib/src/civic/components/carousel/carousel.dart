import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../parts/words.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../page-dots/page_dots.dart';

/// Pages that are turned with a swipe or with the buttons below. It doesn't
/// turn by itself.
///
/// Not everybody turns to the last page, so show what is important in another
/// place too.
///
/// ```dart
/// CivicCarousel(
///   semanticLabel: 'Photos of Zone B',
///   itemCount: 3,
///   itemBuilder: (context, index) => Center(child: Text('Photo $index')),
/// )
/// ```
class CivicCarousel extends StatelessWidget {
  /// A carousel with [itemCount] pages.
  const CivicCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.semanticLabel,
    this.height = 240,
    this.viewportFraction = 1,
    this.initialPage = 0,
    this.controller,
    this.onPageChanged,
    this.previousLabel,
    this.nextLabel,
    this.style,
  });

  /// The number of pages.
  final int itemCount;

  /// Builds a page.
  final IndexedWidgetBuilder itemBuilder;

  /// The name for a screen reader, such as "Photos of Zone B".
  final String semanticLabel;

  /// The height of the pages.
  final double height;

  /// The width of a page, as a fraction of the carousel; below 1 the next pages
  /// are partly visible.
  final double viewportFraction;

  /// The page shown at first. With a [controller], leave it at 0.
  final int initialPage;

  /// Turns the pages from outside and has the current page; null creates one.
  ///
  /// ```dart
  /// CivicCarousel(
  ///   controller: pager,
  ///   semanticLabel: 'Photos',
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called with the index of the page when it changes.
  final ValueChanged<int>? onPageChanged;

  /// The label of the button back; "Previous" in the app's language when null.
  final String? previousLabel;

  /// The label of the button forward; "Next" in the app's language when null.
  final String? nextLabel;

  /// Its style, over [CivicThemeData.carouselStyle].
  ///
  /// Doesn't use `foreground`, `edge`, `padding`, `iconSize`, `textStyle` and
  /// `shadows`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.carouselStyle], const {});
    final shape = civicShape(t, so, RawCorner.medium);
    // The slides' height: [height], or an app's size.
    final tall = civicAsksSize(so)
        ? civicAskedSize(so, Size(0, height)).height
        : height;
    return civicWidthOf(
      so,
      RawCarousel(
        itemCount: itemCount,
        // Each slide built in its own context under the slides' theme, so it
        // follows the theme as the keyboard comes and goes.
        itemBuilder: (context, index) =>
            Builder(builder: (context) => itemBuilder(context, index)),
        initialPage: initialPage,
        viewportFraction: viewportFraction,
        onPageChanged: onPageChanged,
        controller: controller,
        semanticLabel: semanticLabel,
        motion: const RawMotion.timed(
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOutCubic,
        ),
        layoutBuilder: (context, viewport, controls) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: CivicSpacing.s12,
          children: [
            CivicSpringValue(
              value: controls.focused ? 1 : 0,
              role: CivicMotionRole.focus,
              effects: true,
              // The keyboard on the slides: the standard's focus on a block,
              // the slides' ground turned the yellow fill and the dark bar
              // along their foot, inside their box. No ring round them.
              builder: (context, focus, _) => SizedBox(
                height: tall,
                child: _stroked(
                  so.side,
                  shape,
                  ClipPath.shape(
                    shape: shape,
                    child: CustomPaint(
                      foregroundPainter: _FocusBar(
                        t.focusBar.withValues(alpha: t.focusBar.a * focus),
                      ),
                      child: ColoredBox(
                        color: Color.lerp(
                          so.backgroundColor ?? t.surface,
                          t.focus,
                          focus,
                        )!,
                        // A slide drawn on the theme's surface takes the
                        // yellow, its words the dark ink on it.
                        // Always under a theme, so the pages keep their place
                        // as the keyboard arrives.
                        child: CivicTheme(
                          data: focus > 0 ? _focused(t, focus) : t,
                          child: viewport,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Center(
              child: CivicPageDots(
                pageCount: controls.count,
                selectedIndex: controls.page,
                onPageChanged: controls.goToPage,
              ),
            ),
            // Previous at the start and Next at the end; one over the other
            // when the words are too large for one line.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: CivicSpacing.s8,
              runSpacing: CivicSpacing.s8,
              children: [
                CivicButton.secondary(
                  expand: false,
                  onPressed: controls.previous,
                  child: Text(
                    previousLabel ??
                        civicLocalizedText(
                          context,
                          'Previous',
                          RawWidgetsLocalizations.of(context)
                              .previousPageTooltip,
                        ),
                  ),
                ),
                CivicButton.secondary(
                  expand: false,
                  onPressed: controls.next,
                  child: Text(
                    nextLabel ??
                        civicLocalizedText(
                          context,
                          'Next',
                          RawWidgetsLocalizations.of(context).nextPageTooltip,
                        ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // [slides] with [side] stroked round their [shape]; as they are with none.
  static Widget _stroked(
    BorderSide? side,
    OutlinedBorder shape,
    Widget slides,
  ) => side == null
      ? slides
      : DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(shape: shape.copyWith(side: side)),
          child: slides,
        );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RawCarouselController>(
        'controller',
        controller,
        defaultValue: null,
      ),
    );
    properties
      ..add(IntProperty('itemCount', itemCount))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('height', height, defaultValue: 240))
      ..add(
        DoubleProperty('viewportFraction', viewportFraction, defaultValue: 1),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

// The theme on the focused slides: the standard's yellow for the surface
// they are drawn on, at [focus], and the dark ink on it for their words.
CivicThemeData _focused(CivicThemeData t, double focus) {
  Color ink(Color? c) => Color.lerp(c ?? t.textPrimary, t.onFocus, focus)!;
  TextStyle inked(TextStyle s) => s.copyWith(color: ink(s.color));
  CivicTextTheme ramp(CivicTextTheme r) => r.copyWith(
    headingXL: inked(r.headingXL),
    headingL: inked(r.headingL),
    headingM: inked(r.headingM),
    headingS: inked(r.headingS),
    body: inked(r.body),
    bodySmall: inked(r.bodySmall),
    label: inked(r.label),
    caption: inked(r.caption),
    button: inked(r.button),
    code: inked(r.code),
  );
  return t.copyWith(
    surface: Color.lerp(t.surface, t.focus, focus),
    textPrimary: ink(t.textPrimary),
    textSecondary: ink(t.textSecondary),
    text: ramp(t.text),
    compactText: ramp(t.compactText),
  );
}

// The standard's dark focus bar along the foot of the focused slides.
class _FocusBar extends CustomPainter {
  _FocusBar(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0) return;
    canvas.drawRect(
      Rect.fromLTWH(
        0,
        size.height - CivicMetrics.bar,
        size.width,
        CivicMetrics.bar,
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_FocusBar old) => old.color != color;
}
