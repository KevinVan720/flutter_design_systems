import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'pagination.dart';

/// Turns the pages of an [AntCarousel] from outside.
///
/// {@category Data}
typedef AntCarouselController = RawCarouselController;

/// Pictures or cards, shown one at a time and turned with a swipe or the arrow
/// keys.
///
/// A line for each page is at the bottom; pressing it shows that page.
///
/// ```dart
/// AntCarousel(
///   itemCount: rooms.length,
///   height: 220,
///   semanticLabel: 'Rooms',
///   itemBuilder: (context, index) => RoomPicture(rooms[index]),
/// )
/// ```
///
/// {@category Data}
class AntCarousel extends StatelessWidget {
  /// A carousel with [itemCount] pages.
  const AntCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
    this.initialPage = 0,
    this.viewportFraction = 1,
    this.loop = false,
    this.autoplayInterval,
    this.onPageChanged,
    this.semanticLabel,
    this.showIndicator = true,
    this.showArrows = false,
    this.height,
    this.style,
  });

  /// The number of pages.
  final int itemCount;

  /// Builds a page.
  final IndexedWidgetBuilder itemBuilder;

  /// Turns the pages from outside; null creates one.
  final AntCarouselController? controller;

  /// The index of the page shown at first.
  final int initialPage;

  /// The width of a page, as a fraction of the carousel; below 1 the next pages
  /// are partly visible.
  final double viewportFraction;

  /// Whether the first page follows the last.
  final bool loop;

  /// The time after which it turns by itself; null for never. It waits while
  /// the pointer or the focus is on it, and never turns when the user asked for
  /// less motion.
  final Duration? autoplayInterval;

  /// Called with the index of the page when it changes.
  final ValueChanged<int>? onPageChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether a line for each page is shown at the bottom.
  final bool showIndicator;

  /// Whether arrows are shown at the sides, on a desktop.
  final bool showArrows;

  /// The height of a page; when null, the available height, or 220 where that
  /// has no limit.
  final double? height;

  /// Its style, over [AntThemeData.carouselStyle]. `borderRadius` is for the
  /// pages.
  ///
  /// Uses only this, `backgroundColor`, `sideColor`, `side` and `shadows`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).carouselStyle];
    final peeks = viewportFraction < 1;
    final corners = AntPart(context, layers, const {}).look.borderRadius;
    Widget cut(Widget child) => corners == null
        ? child
        : RawClipRRect(borderRadius: corners, child: child);
    return RawCarousel(
      itemCount: itemCount,
      controller: controller,
      initialPage: initialPage,
      viewportFraction: viewportFraction,
      loop: loop,
      autoplayInterval: autoplayInterval,
      onPageChanged: onPageChanged,
      semanticLabel: semanticLabel,
      clipBehavior: peeks ? Clip.hardEdge : Clip.none,
      itemBuilder: (context, index) => peeks
          ? cut(itemBuilder(context, index))
          : itemBuilder(context, index),
      layoutBuilder: (context, viewport, controls) {
        final part = AntPart(context, layers, {
          if (controls.focused) WidgetState.focused,
        });
        final phone = part.isMobile;
        return LayoutBuilder(
          builder: (context, box) {
            final tall = height ?? (box.hasBoundedHeight ? null : 220.0);
            // Where not every line has room for a finger, they only show the
            // slide.
            final target = RawTapTargets.of(context).sizeOn().width;
            final presses = controls.count * target <= box.maxWidth - 32;
            return SizedBox(
              height: tall,
              child: part.surface(
                AntFace(
                  fill: part.colors.container.withValues(alpha: 0),
                  radius: 0,
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (peeks) viewport else cut(viewport),
                    if (showIndicator && controls.count > 1)
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: phone ? 6 : 12,
                        child: phone && !presses
                            ? Center(
                                child: AntPageIndicator(
                                  pageCount: controls.count,
                                  page: controls.page,
                                ),
                              )
                            : _Lines(
                                controls: controls,
                                onPressed: presses ? controls.goToPage : null,
                              ),
                      ),
                    if (showArrows && !phone) ...[
                      PositionedDirectional(
                        start: 8,
                        top: 0,
                        bottom: 0,
                        child: _Arrow(isNext: false, press: controls.previous),
                      ),
                      PositionedDirectional(
                        end: 8,
                        top: 0,
                        bottom: 0,
                        child: _Arrow(isNext: true, press: controls.next),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('itemCount', itemCount))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

const Color _white = Color(0xFFFFFFFF);

// A short line for each slide, that of the one that shows longer and white.
class _Lines extends StatelessWidget {
  const _Lines({required this.controls, required this.onPressed});

  final RawCarouselDetails controls;
  final ValueChanged<int>? onPressed;

  @override
  Widget build(BuildContext context) {
    final phone = AntTheme.of(context).isMobile;
    final press = onPressed;
    final words = RawWidgetsLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < controls.count; i++)
          Flexible(
            child: press == null
                ? _line(context, i == controls.page, phone, const {})
                : RawButton(
                    onPressed: () => press(i),
                    semanticLabel: words.carouselSlideLabel(i, controls.count),
                    semanticSelected: i == controls.page,
                    mouseCursor: SystemMouseCursors.click,
                    builder: (context, states, _) => SizedBox(
                      height: math.max(
                        11,
                        RawTapTargets.of(context).sizeOn().height,
                      ),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        widthFactor: 1,
                        child: _line(
                          context,
                          i == controls.page,
                          phone,
                          states,
                        ),
                      ),
                    ),
                  ),
          ),
      ],
    );
  }

  Widget _line(
    BuildContext context,
    bool open,
    bool phone,
    Set<WidgetState> states,
  ) {
    final part = AntPart(context, const [], states);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: phone
            ? math.max(1.5, (RawTapTargets.of(context).sizeOn().width - 13) / 2)
            : 4,
      ),
      child: AntSurface(
        duration: antSlow,
        face: AntFace(
          fill: phone
              ? (open ? part.colors.primary.base : part.colors.textQuaternary)
              : _white.withValues(
                  alpha: open
                      ? 1
                      : part.isHovered
                      ? 0.75
                      : 0.2,
                ),
          radius: phone ? 1 : 3,
          focus: part.isFocused,
        ),
        child: AnimatedContainer(
          duration: rawReduceMotionOf(context) ? Duration.zero : antSlow,
          curve: antEaseInOut,
          width: phone ? (open ? 13 : 3) : (open ? 24 : 16),
          height: 3,
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.isNext, required this.press});

  final bool isNext;
  final VoidCallback? press;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return Center(
      child: RawButton(
        onPressed: press,
        semanticLabel: isNext
            ? words.nextPageTooltip
            : words.previousPageTooltip,
        // One that leads nowhere is not there to see.
        mouseCursor: press == null
            ? MouseCursor.defer
            : SystemMouseCursors.click,
        builder: (context, states, _) {
          final part = AntPart(context, const [], states);
          return AntPressable(
            child: AntSurface(
              face: AntFace(
                fill: _white.withValues(alpha: 0),
                radius: 1,
                focus: part.isFocused,
              ),
              child: AnimatedOpacity(
                duration: rawReduceMotionOf(context) ? Duration.zero : antSlow,
                opacity: part.isDisabled
                    ? 0
                    : part.isHovered || part.isFocused
                    ? 1
                    : 0.4,
                child: SizedBox.square(
                  dimension: 16,
                  child: CustomPaint(
                    painter: _Chevron(
                      right: isNext == (part.direction == TextDirection.ltr),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// Two sides of a square that stands on its corner.
class _Chevron extends CustomPainter {
  const _Chevron({required this.right});

  final bool right;

  @override
  void paint(Canvas canvas, Size size) {
    final way = right ? 1 : -1;
    final middle = size.center(Offset.zero);
    final tip = middle + Offset(7.0 * way, 0);
    canvas.drawPath(
      Path()
        ..moveTo(middle.dx, middle.dy - 7)
        ..lineTo(tip.dx, tip.dy)
        ..lineTo(middle.dx, middle.dy + 7),
      Paint()
        ..color = _white
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_Chevron old) => old.right != right;
}
