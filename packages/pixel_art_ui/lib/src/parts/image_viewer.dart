import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../grid/motion.dart';
import '../grid/shape.dart';
import '../theme/colors.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'focus.dart';
import 'overlays.dart' show PixelTooltip;
import 'progress.dart' show PixelSpinner;

export 'package:ui_core/ui_core.dart' show RawViewerImage;

// From this width on there is room for keys beside a picture.
const double _wideFrom = 700;

/// A small picture that opens the image viewer at itself: one of [images], in a
/// frame that stands off the page, as large as the box it is given. A press sinks
/// it. The picture itself stays sharp: only its frame is drawn in pixels.
///
/// The viewer opens out of it, and closes into the small picture of the image
/// shown last.
///
/// ```dart
/// const AspectRatio(
///   aspectRatio: 3 / 2,
///   child: PixelThumbnail(
///     images: [
///       RawViewerImage(
///         AssetImage('images/walk.jpg'),
///         title: 'A path through birch trees',
///       ),
///     ],
///     index: 0,
///   ),
/// )
/// ```
///
/// {@category Containers}
class PixelThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const PixelThumbnail({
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

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it appears.
  final bool autofocus;

  /// Overrides, over [PixelThemeData.mediaStyle], for the frame in each state:
  /// its face (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), its
  /// outline (`sideColor`), its corners (`corners`) and its drop (`depth`).
  ///
  /// Reads only `backgroundColor`, `sideColor`, `corners`, `depth` and
  /// `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) => RawThumbnail(
    images: images,
    index: index,
    borderRadius: BorderRadius.zero,
    semanticLabel: semanticLabel,
    focusNode: focusNode,
    autofocus: autofocus,
    onPressed:
        onPressed ??
        () =>
            showPixelImageViewer(context, images: images, initialIndex: index),
    builder: (context, states, picture) =>
        _Picture(states: states, style: style, child: child ?? picture),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('images', images.length))
      ..add(IntProperty('index', index))
      ..add(DiagnosticsProperty<Widget>('child', child, defaultValue: null))
      ..add(ObjectFlagProperty.has('onPressed', onPressed))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<PixelStyle>('style', style, defaultValue: null),
      );
  }
}

// A picture in its frame, on its drop. [chosen] false or true: one of a row, of
// which one is shown; the others are dithered back.
class _Picture extends StatelessWidget {
  const _Picture({
    required this.states,
    required this.child,
    this.style,
    this.chosen,
  });

  final Set<WidgetState> states;
  final Widget child;
  final PixelStyle? style;
  final bool? chosen;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final u = PixelGrid.of(context).unit;
    final look = PixelStyleOf([style, theme.mediaStyle], states);
    final relief = look.relief(theme.relief);
    final drop = look.band(relief.drop);
    final pressed = states.contains(WidgetState.pressed);
    final sink = pressed ? drop : 0;
    final hovered = states.contains(WidgetState.hovered);
    final shown = chosen ?? false;
    return PixelFocusMark(
      shown: states.contains(WidgetState.focused),
      insets: EdgeInsets.only(top: sink.toDouble(), bottom: drop.toDouble()),
      child: PixelPaint(
        painter: (canvas) => canvas.window(
          colors: c,
          effects: PixelRelief(
            band: relief.band,
            bevels: relief.bevels,
            light: false,
            drop: drop,
          ),
          ramp: shown ? c.fill : look.ramp(c.surface),
          edge: look.sideColor,
          corner: look.cornerSteps(
            PixelCorners.small,
            height: canvas.height - drop,
          ),
          state: pressed
              ? PixelKeyState.pressed
              : (hovered ? PixelKeyState.hover : PixelKeyState.rest),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            3 * u,
            (3 + sink) * u,
            3 * u,
            (3 + drop - sink) * u,
          ),
          child: PixelPaint(
            foregroundPainter: chosen == false && !hovered
                ? (canvas) => canvas.dither(
                    0,
                    0,
                    canvas.width,
                    canvas.height,
                    c.background,
                    8,
                  )
                : null,
            child: ClipRect(child: SizedBox.expand(child: child)),
          ),
        ),
      ),
    );
  }
}

/// Shows [images] over the whole app, one at a time, from the [initialIndex]th
/// on: turned with a swipe or the arrow keys, zoomed with a pinch, a double tap
/// or the wheel, put away with a pull, Escape, Space or its key. Completes with
/// the index of the image shown last.
///
/// The images stand under a bar with their title and the keys, and over a row
/// with all of them small, those not shown dithered back. The pictures are never
/// drawn in pixels. It opens out of the image's [PixelThumbnail], where one is
/// on the page, and closes into that of the image shown last. [actionsBuilder]
/// adds keys at the top (share, delete) for the image shown.
///
/// ```dart
/// showPixelImageViewer(
///   context,
///   images: photos,
///   actionsBuilder: (context, index) => [
///     PixelIconButton(
///       flat: true,
///       onPressed: () {},
///       icon: const PixelIcon(PixelIcons.upload),
///       semanticLabel: 'Share',
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
Future<int?> showPixelImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final theme = PixelTheme.of(context);
  Widget own(WidgetBuilder build) => themes.wrap(
    PixelTheme(
      data: theme,
      child: Builder(
        builder: (context) => DefaultTextStyle(
          style: PixelTheme.of(context).textTheme.body
              .copyWith(color: theme.colors.text),
          child: Builder(builder: build),
        ),
      ),
    ),
  );
  // What the viewer asks for outside its own drawing, with the page's sizes.
  final grid = PixelGrid.of(context);
  final bar = _barHeight(context, theme);
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      paddingOf: (context, size) => _paddingOf(context, size, grid, bar),
      loadingBuilder: (context, progress) =>
          own((context) => const PixelSpinner()),
      errorBuilder: (context, retry) => own((context) => _Failed(retry: retry)),
      layoutBuilder: (context, details, pictures) => own(
        (context) => _Layout(
          details: details,
          pictures: pictures,
          actionsBuilder: actionsBuilder,
        ),
      ),
    ),
  );
}

// The bar's height without the screen's own edge: its words grow with the
// reader's text.
double _barHeight(BuildContext context, PixelThemeData theme) =>
    PixelGrid.of(context).art(
      9 +
          math.max(
            pixelKeyFace(context, theme) + theme.relief.band,
            pixelLineArt(context, theme.textTheme.title) +
                pixelLineArt(context, theme.textTheme.caption),
          ),
    );

// A small picture with its frame and drop, in art pixels.
(int, int) _small(bool wide) => wide ? (34, 27) : (29, 24);

EdgeInsets _paddingOf(
  BuildContext context,
  Size size,
  PixelGrid grid,
  double bar,
) {
  final edge = MediaQuery.paddingOf(context);
  final wide = size.width > _wideFrom;
  final side = wide ? grid.art(40) : 0.0;
  return EdgeInsets.fromLTRB(
    math.max(side, edge.left),
    edge.top + bar + grid.art(6),
    math.max(side, edge.right),
    edge.bottom + grid.art(_small(wide).$2 + 18),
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
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([theme.imageViewerStyle], const {});
    final ground = look.backgroundColor ?? c.background;
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final wide = MediaQuery.sizeOf(context).width > _wideFrom;
    final image = details.image;
    final place = details.count > 1
        ? words.positionLabel(details.index + 1, details.count)
        : null;
    final caption = image.caption;
    final small = theme.textTheme.caption.copyWith(color: c.textMuted);
    // The bar and the row come in three steps as the viewer opens, and go when
    // they are not wanted; at once under Reduce Motion.
    Widget shown(Widget child, {int from = 0}) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: details.showsControls ? 1 : 0),
          duration: rawReduceMotionOf(context)
              ? Duration.zero
              : theme.motion.frames(3),
          curve: const PixelSteps(3),
          builder: (context, t, child) => Visibility.maintain(
            visible: t > 0,
            child: Transform.translate(
              offset: Offset(0, (from * (1 - t)).round() * u),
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
      bool flat = true,
    }) => PixelTooltip(
      message: label,
      child: PixelIconButton(
        flat: flat,
        onPressed: press,
        icon: PixelTheme.glyph(context, glyph),
        semanticLabel: label,
      ),
    );
    Widget beside(Widget child) => Center(child: shown(child));
    return Stack(
      fit: StackFit.expand,
      children: [
        // The page goes behind the viewer's ground a dither step at a time.
        AnimatedBuilder(
          animation: details.presence,
          builder: (context, _) => PixelPaint(
            painter: (canvas) {
              final level = (details.presence.value * 4).ceil() * 4;
              if (level >= 16) {
                canvas.rect(0, 0, canvas.width, canvas.height, ground);
              } else {
                canvas.dither(0, 0, canvas.width, canvas.height, ground, level);
              }
            },
            child: const SizedBox.expand(),
          ),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            from: -8,
            PixelPaint(
              painter: (canvas) => canvas
                ..rect(0, 0, canvas.width, canvas.height, c.surface.face)
                ..rect(
                  0,
                  canvas.height - 1,
                  canvas.width,
                  1,
                  look.outline(c.edge),
                ),
              child: Padding(
                padding: EdgeInsets.only(
                  left: edge.left,
                  right: edge.right,
                  top: grid.ceilExtent(edge.top),
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: _barHeight(context, theme),
                  ),
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      grid.art(8),
                      grid.art(3),
                      grid.art(4),
                      grid.art(4),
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
                                  PixelText(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.title.copyWith(
                                      color: look.words(c.text),
                                    ),
                                  ),
                                // The place whole; only the caption is cut.
                                if (place != null || caption != null)
                                  Row(
                                    children: [
                                      if (place != null)
                                        PixelText(
                                          place,
                                          maxLines: 1,
                                          style: small,
                                        ),
                                      if (caption != null)
                                        Expanded(
                                          child: PixelText(
                                            place == null
                                                ? caption
                                                : ' · $caption',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: small,
                                          ),
                                        ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const PixelGapX(4),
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
            start: grid.art(8),
            top: 0,
            bottom: 0,
            child: beside(
              key(
                words.previousImageTooltip,
                RawGlyph.chevronStart,
                details.previous,
                flat: false,
              ),
            ),
          ),
          PositionedDirectional(
            end: grid.art(8),
            top: 0,
            bottom: 0,
            child: beside(
              key(
                words.nextImageTooltip,
                RawGlyph.chevronEnd,
                details.next,
                flat: false,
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
              from: 8,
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

// The images small, in a row; the one shown has a frame in the fill colour and
// is kept in view, the others are dithered back.
class _Strip extends StatefulWidget {
  const _Strip({required this.details, required this.wide});

  final RawImageViewerDetails details;
  final bool wide;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  final ScrollController _controller = ScrollController();

  // Between two, and at both ends, in art pixels.
  static const int _gap = 4, _pad = 8;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _show());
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

  // The one shown in the middle, as far as the row goes; whole pixels.
  void _show() {
    if (!mounted || !_controller.hasClients) return;
    final grid = PixelGrid.of(context);
    final (w, _) = _small(widget.wide);
    final position = _controller.position;
    _controller.jumpTo(
      grid
          .floorExtent(
            math.max(
              0,
              grid.art(widget.details.index * (w + _gap) + w ~/ 2 + _pad) -
                  position.viewportDimension / 2,
            ),
          )
          .clamp(position.minScrollExtent, position.maxScrollExtent),
    );
  }

  @override
  Widget build(BuildContext context) {
    final details = widget.details;
    final grid = PixelGrid.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final (w, h) = _small(widget.wide);
    return SizedBox(
      height: grid.art(h + 12),
      width: grid.art(details.count * (w + _gap) - _gap + 2 * _pad),
      child: ListView.builder(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        padding: EdgeInsetsDirectional.only(
          start: grid.art(_pad),
          end: grid.art(_pad - _gap),
          top: grid.art(5),
        ),
        itemExtent: grid.art(w + _gap),
        itemCount: details.count,
        itemBuilder: (context, i) {
          final chosen = i == details.index;
          return Align(
            alignment: AlignmentDirectional.topStart,
            child: SizedBox(
              width: grid.art(w),
              height: grid.art(h),
              child: RawButton(
                onPressed: () => details.goTo(i),
                semanticLabel:
                    details.images[i].semanticLabel ??
                    details.images[i].title ??
                    words.positionLabel(i + 1, details.count),
                semanticSelected: chosen,
                excludeSemantics: true,
                builder: (context, states, _) => _Picture(
                  states: states,
                  chosen: chosen,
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
        PixelText(words.imageErrorLabel, textAlign: TextAlign.center),
        const PixelGapY(6),
        PixelButton(onPressed: retry, child: Text(words.retryButtonLabel)),
      ],
    );
  }
}
