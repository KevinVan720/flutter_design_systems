/// Images over the whole screen, one at a time, on the page's lacquer.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'corners.dart';
import 'feedback.dart' show LacquerSpinner;
import 'paint.dart';
import 'popovers.dart' show LacquerTooltip;
import 'spring_value.dart';
import 'states.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

// From this width on there is room for keys beside a picture.
const double _wideFrom = 700;

/// A small picture that opens the image viewer at itself: one of [images], in a
/// frame strung with brass as large as the box it is given.
///
/// The viewer opens out of it, and closes into the small picture of the image
/// shown last.
///
/// ```dart
/// const AspectRatio(aspectRatio: 3 / 2, child: LacquerThumbnail(images: [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')], index: 0))
/// ```
class LacquerThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const LacquerThumbnail({
    super.key,
    required this.images,
    required this.index,
    this.child,
    this.onPressed,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The images the viewer turns through.
  final List<RawViewerImage> images;

  /// Which of them this is.
  final int index;

  /// Your own small picture, in place of the image's.
  final Widget? child;

  /// What a press does; null: it opens the viewer.
  final VoidCallback? onPressed;

  /// What a screen reader says; null: the image's title.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Overrides for its frame: `side` the brass string, `shape` (as given),
  /// `borderRadius` or `corners` its outline and `fill` the ground behind the
  /// picture.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius` and `corners`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final layered = RawStyleOf([style], const {});
    final shape = lacquerShape(
      theme,
      RawCorner.small,
      side: BorderSide(color: theme.colors.metal, width: theme.stroke),
      styleSide: layered.side,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius:
          RawCornerBorder.maybeFrom(shape)?.borderRadius
              .resolve(Directionality.of(context)) ??
          BorderRadius.zero,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showLacquerImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      builder: (context, states, picture) => _Picture(
        shape: shape,
        fill: layered.backgroundColor,
        states: states,
        child: child ?? picture,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('images', images.length))
      ..add(IntProperty('index', index))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

// A picture in its frame. Pointed at, a sheen of brass lies on it; pressed, it is
// shaded; the keys' two lines stand inside its ends, on ebony so that they show on
// any picture.
class _Picture extends StatelessWidget {
  const _Picture({
    required this.shape,
    required this.states,
    this.fill,
    this.veil,
    required this.child,
  });

  final OutlinedBorder shape;
  final Set<WidgetState> states;
  final Color? fill;
  final Color? veil;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = LacquerTheme.of(context).colors;
    return LacquerStateSprings(
      states: states,
      builder: (context, v, child) => CustomPaint(
        foregroundPainter: _FramePainter(
          shape: shape,
          veil: veil ?? const Color(0x00000000),
          sheen: c.metal,
          line: c.metalLight,
          ebony: c.ebony,
          v: v,
          direction: Directionality.of(context),
        ),
        child: child,
      ),
      child: ClipPath(
        clipper: LacquerInsideClipper(
          shape,
          shape.side.width / 2,
          Directionality.of(context),
        ),
        child: ColoredBox(color: fill ?? c.sunk, child: child),
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  const _FramePainter({
    required this.shape,
    required this.veil,
    required this.sheen,
    required this.line,
    required this.ebony,
    required this.v,
    required this.direction,
  });

  final OutlinedBorder shape;
  final Color veil;
  final Color sheen;
  final Color line;
  final Color ebony;
  final LacquerStateValues v;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final inside = lacquerInside(
      shape,
      rect,
      shape.side.width,
      textDirection: direction,
    );
    void lay(Color color) {
      if (color.a > 0) canvas.drawPath(inside, Paint()..color = color);
    }

    lay(veil.withValues(alpha: veil.a * (1 - v.hover)));
    lay(sheen.withValues(alpha: 0.16 * v.hover * (1 - v.press)));
    lay(const Color(0xFF000000).withValues(alpha: 0.28 * v.press));
    for (final (color, width) in [(ebony, 5.0), (line, 2.0)]) {
      lacquerPaintEndLines(
        canvas,
        rect,
        color,
        v.focus,
        inset: 8,
        stroke: width,
        reach: 0.6 + (width - 2) / math.max(1, size.height),
      );
    }
    shape.paint(canvas, rect, textDirection: direction);
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.shape != shape ||
      old.veil != veil ||
      old.sheen != sheen ||
      old.line != line ||
      old.ebony != ebony ||
      old.v.hover != v.hover ||
      old.v.press != v.press ||
      old.v.focus != v.focus ||
      old.direction != direction;
}

/// Shows [images] over the whole app, one at a time, from the [initialIndex]th
/// on: turned with a swipe or the arrow keys, zoomed with a pinch, a double tap
/// or the wheel, put away with a pull, Escape, Space or its key. Completes with
/// the index of the image shown last.
///
/// The images stand on the page's lacquer, under their title with the keys beside
/// it and over a row with all of them small. It opens out of the image's
/// [LacquerThumbnail], where one is on the page, and closes into that of the image
/// shown last. [actionsBuilder] adds keys at the top (share, delete) for the
/// image shown.
///
/// ```dart
/// showLacquerImageViewer(context, images: photos, actionsBuilder: (context, index) => [LacquerIconButton(onPressed: () {}, icon: const Icon(LucideIcons.share2), semanticLabel: 'Share')])
/// ```
Future<int?> showLacquerImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final theme = LacquerTheme.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget dressed(Widget child) =>
      themes.wrap(DefaultTextStyle(style: theme.textTheme.body, child: child));
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      paddingOf: (context, size) => _paddingOf(context, size, theme),
      loadingBuilder: (context, progress) =>
          dressed(LacquerSpinner(value: progress, size: 40)),
      errorBuilder: (context, retry) => dressed(_Failed(retry: retry)),
      layoutBuilder: (context, details, pictures) => dressed(
        _Layout(
          details: details,
          pictures: pictures,
          actionsBuilder: actionsBuilder,
        ),
      ),
    ),
  );
}

// The bar's height: its words grow with the reader's text.
double _barHeight(BuildContext context, LacquerThemeData theme) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) =>
      scaler.scale(style.fontSize ?? 15) * (style.height ?? 1.4);
  return math.max(
    LacquerIconButton.size + LacquerSpacing.regular,
    line(theme.textTheme.heading) +
        line(theme.textTheme.secondary) +
        LacquerSpacing.regular,
  );
}

Size _small(bool wide) => wide ? const Size(66, 48) : const Size(54, 40);

EdgeInsets _paddingOf(BuildContext context, Size size, LacquerThemeData theme) {
  final edge = MediaQuery.paddingOf(context);
  final wide = size.width > _wideFrom;
  final side = wide ? 84.0 : 0.0;
  return EdgeInsets.fromLTRB(
    math.max(side, edge.left),
    edge.top + _barHeight(context, theme) + LacquerSpacing.regular,
    math.max(side, edge.right),
    edge.bottom + _small(wide).height + 3 * LacquerSpacing.regular,
  );
}

class _Layout extends StatelessWidget {
  const _Layout({
    required this.details,
    required this.pictures,
    required this.actionsBuilder,
  });

  final RawImageViewerDetails details;
  final Widget pictures;
  final List<Widget> Function(BuildContext context, int index)? actionsBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([theme.imageViewerStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final wide = MediaQuery.sizeOf(context).width > _wideFrom;
    final image = details.image;
    final place = [
      if (details.count > 1)
        words.positionLabel(details.index + 1, details.count),
      ?image.caption,
    ].join(' · ');
    final ground = layered.backgroundColor ?? c.background;
    final still = rawReduceMotionOf(context);
    // The bar and the row fade in as the viewer opens and go when they are not
    // wanted.
    Widget shown(Widget child, {double from = 0}) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: LacquerSpringValue(
          value: details.showsControls ? 1 : 0,
          spring: theme.motion.panelSpring,
          builder: (context, t, child) => Opacity(
            opacity: t.clamp(0, 1),
            child: Transform.translate(
              offset: still ? Offset.zero : Offset(0, from * (1 - t)),
              child: child,
            ),
          ),
          child: child,
        ),
      ),
    );
    Widget key(
      String label,
      RawGlyph glyph,
      VoidCallback? press, {
      LacquerStyle? style,
    }) => LacquerTooltip(
      message: label,
      child: LacquerIconButton(
        onPressed: press,
        icon: lacquerGlyph(context, glyph),
        semanticLabel: label,
        style: style,
      ),
    );
    // Beside a picture a key is a plate of its own: it may stand on the picture.
    final beside = LacquerStyle(
      backgroundColor: WidgetStatePropertyAll(c.raised),
      sideColor: WidgetStatePropertyAll(c.metal.withValues(alpha: 0.75)),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: ColoredBox(color: ground),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            from: -LacquerSpacing.regular,
            // Zoomed in, a picture goes under the bar.
            DecoratedBox(
              decoration: BoxDecoration(
                color: ground,
                border: Border(
                  bottom: BorderSide(
                    color:
                        layered.sideColor ?? Color.lerp(c.line, c.metal, 0.45)!,
                    width: theme.stroke,
                  ),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  left: edge.left,
                  right: edge.right,
                  top: edge.top,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: _barHeight(context, theme),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: LacquerSpacing.regular,
                      end: LacquerSpacing.small,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          // The picture says both to a screen reader.
                          child: ExcludeSemantics(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (image.title case final title?)
                                  Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.heading
                                        .copyWith(
                                          color:
                                              layered.foregroundColor ?? c.text,
                                        )
                                        .merge(layered.textStyle),
                                  ),
                                if (place.isNotEmpty)
                                  Text(
                                    place,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.secondary,
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: LacquerSpacing.small),
                        ...?actionsBuilder?.call(context, details.index),
                        if (details.hasMouse) ...[
                          key(
                            words.zoomOutTooltip,
                            RawGlyph.remove,
                            details.zoomOut,
                          ),
                          key(
                            words.zoomInTooltip,
                            RawGlyph.add,
                            details.zoomIn,
                          ),
                        ],
                        key(
                          words.closeButtonLabel,
                          RawGlyph.close,
                          details.close,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (details.hasMouse && wide && details.count > 1) ...[
          PositionedDirectional(
            start: LacquerSpacing.regular + 4,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                key(
                  words.previousImageTooltip,
                  RawGlyph.chevronStart,
                  details.previous,
                  style: beside,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: LacquerSpacing.regular + 4,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                key(
                  words.nextImageTooltip,
                  RawGlyph.chevronEnd,
                  details.next,
                  style: beside,
                ),
              ),
            ),
          ),
        ],
        if (details.count > 1)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: shown(
              from: LacquerSpacing.regular,
              ColoredBox(
                color: ground,
                child: Padding(
                  padding: EdgeInsets.only(
                    left: edge.left,
                    right: edge.right,
                    bottom: edge.bottom,
                  ),
                  child: Center(
                    heightFactor: 1,
                    child: _Strip(details: details, wide: wide),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// The images small, in a row; the one shown stands clear in a wider string of
// brass, and is kept in view.
class _Strip extends StatefulWidget {
  const _Strip({required this.details, required this.wide});

  final RawImageViewerDetails details;
  final bool wide;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  final ScrollController _controller = ScrollController();

  Size get _size => _small(widget.wide);
  static const double _gap = LacquerSpacing.small;
  static const double _pad = LacquerSpacing.regular;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _show(now: true));
  }

  @override
  void didUpdateWidget(_Strip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.details.index != widget.details.index) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _show());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // The one shown in the middle, as far as the row goes.
  void _show({bool now = false}) {
    if (!mounted || !_controller.hasClients) return;
    final position = _controller.position;
    final to =
        (widget.details.index * (_size.width + _gap) +
                _size.width / 2 +
                _pad -
                position.viewportDimension / 2)
            .clamp(position.minScrollExtent, position.maxScrollExtent);
    if (now || rawReduceMotionOf(context)) {
      position.jumpTo(to);
    } else {
      position
          .animateTo(
            to,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
          )
          .ignore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final details = widget.details;
    final words = RawWidgetsLocalizations.of(context);
    return SizedBox(
      height: _size.height + 2 * _pad,
      width: details.count * (_size.width + _gap) - _gap + 2 * _pad,
      child: ListView.builder(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.only(
          start: _pad,
          end: _pad - _gap,
        ),
        itemExtent: _size.width + _gap,
        itemCount: details.count,
        itemBuilder: (context, i) {
          final chosen = i == details.index;
          return Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox.fromSize(
              size: _size,
              child: RawButton(
                onPressed: () => details.goTo(i),
                semanticLabel:
                    details.images[i].semanticLabel ??
                    details.images[i].title ??
                    words.positionLabel(i + 1, details.count),
                semanticSelected: chosen,
                excludeSemantics: true,
                builder: (context, states, _) => _Picture(
                  shape: lacquerShape(
                    theme,
                    RawCorner.extraSmall,
                    side: BorderSide(
                      color: chosen ? c.metal : c.line,
                      width: chosen ? 2 * theme.stroke : theme.stroke,
                    ),
                  ),
                  states: states,
                  veil: chosen ? null : c.background.withValues(alpha: 0.45),
                  child: details.thumbnail(i),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// What stands in the place of a picture that did not load.
class _Failed extends StatelessWidget {
  const _Failed({required this.retry});

  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(words.imageErrorLabel, textAlign: TextAlign.center),
        const SizedBox(height: LacquerSpacing.medium),
        LacquerButton(onPressed: retry, child: Text(words.retryButtonLabel)),
      ],
    );
  }
}
