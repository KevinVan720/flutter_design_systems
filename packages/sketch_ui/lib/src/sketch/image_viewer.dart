/// Images over the whole screen, one at a time, on a page of the sketchbook.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'display.dart' show SketchSpinner;
import 'icons.dart';
import 'parts/spring.dart';
import 'parts/styled.dart';
import 'pencil.dart';
import 'popovers.dart' show SketchTooltip;
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

// From this width on there is room for keys beside a picture.
const double _wideFrom = 700;

/// A small picture that opens the image viewer at itself: one of [images], in a
/// pencil frame as large as the box it is given.
///
/// The viewer opens out of it, and closes into the small picture of the image
/// shown last.
///
/// ```dart
/// const AspectRatio(aspectRatio: 3 / 2, child: SketchThumbnail(images: [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')], index: 0))
/// ```
///
/// {@category Display}
class SketchThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const SketchThumbnail({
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

  /// Whether it takes the keyboard's focus when it is first shown.
  final bool autofocus;

  /// Overrides, over [SketchThemeData.mediaStyle]: the paper round the picture
  /// and its line.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding` and `shadows`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final direction = Directionality.of(context);
    final layered = RawStyleOf([style, theme.mediaStyle], const {});
    final seed = sketchSeed(images[index].title ?? index);
    final room =
        layered.padding(direction)?.resolve(direction) ??
        const EdgeInsets.all(3);
    final face = _pictureFrame(theme, layered);
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: face.radii.resolve(direction),
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showSketchImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      builder: (context, states, picture) => _Picture(
        face: face,
        room: room,
        seed: seed,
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
        DiagnosticsProperty<SketchStyle>('style', style, defaultValue: null),
      );
  }
}

SketchDecoration _pictureFrame(SketchThemeData theme, RawStyleOf style) =>
    sketchDecoration(
      theme,
      style,
      SketchDecoration(
        fill: theme.colors.surface,
        edge: theme.colors.pencil,
        stroke: theme.stroke,
      ),
      corners: const RawCorners.all(RawCorner.small),
      size: const Size(160, 120),
    );

// A picture in its pencil frame. Pointed at, the line is darker; pressed, the
// picture is shaded; after a key the frame is drawn once more in the accent, as
// a field's is, for there are no words to scribble under.
class _Picture extends StatelessWidget {
  const _Picture({
    required this.face,
    required this.room,
    required this.seed,
    required this.states,
    this.chosen = false,
    required this.child,
  });

  final SketchDecoration face;
  final EdgeInsets room;
  final int seed;
  final Set<WidgetState> states;
  final bool chosen;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = SketchTheme.of(context).colors;
    final direction = Directionality.of(context);
    final pressed = states.contains(WidgetState.pressed);
    final marked = chosen || states.contains(WidgetState.focused);
    final inner = sketchNested(face, room.left, direction);
    return SketchFrame(
      seed: seed,
      decoration: face.copyWith(
        edge: marked
            ? c.accent
            : states.contains(WidgetState.hovered)
            ? c.text
            : null,
        emphasis: marked || pressed ? 1 : 0,
      ),
      child: Padding(
        padding: room,
        child: ClipPath(
          clipper: SketchDecorationClipper(inner, direction),
          child: ColoredBox(
            color: c.sunk,
            child: Stack(
              fit: StackFit.expand,
              children: [
                child,
                AnimatedOpacity(
                  opacity: pressed ? 1 : 0,
                  duration: rawReduceMotionOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 90),
                  child: ColoredBox(color: c.pressOverlay),
                ),
              ],
            ),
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
/// The images stand on the page's paper, under their title with the keys beside
/// it and over a row with all of them small. It opens out of the image's
/// [SketchThumbnail], where one is on the page, and closes into that of the image
/// shown last. [actionsBuilder] adds keys at the top (share, delete) for the
/// image shown.
///
/// ```dart
/// showSketchImageViewer(context, images: photos, actionsBuilder: (context, index) => [SketchIconButton(onPressed: () {}, icon: const SketchIcon(SketchIcons.share2), semanticLabel: 'Share')])
/// ```
///
/// {@category Display}
Future<int?> showSketchImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final theme = SketchTheme.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget dressed(Widget child) => themes.wrap(
    DefaultTextStyle(
      style: theme.textTheme.body.copyWith(color: theme.colors.text),
      child: child,
    ),
  );
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      paddingOf: (context, size) => _paddingOf(context, size, theme),
      loadingBuilder: (context, progress) =>
          dressed(SketchSpinner(value: progress, size: 40)),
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
double _barHeight(BuildContext context, SketchThemeData theme) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) =>
      scaler.scale(style.fontSize ?? 15) * (style.height ?? 1.4);
  return math.max(
    theme.controlHeight + SketchSpacing.regular,
    line(theme.textTheme.section) +
        line(theme.textTheme.bodySmall) +
        SketchSpacing.regular,
  );
}

Size _small(bool wide) => wide ? const Size(66, 48) : const Size(54, 40);

EdgeInsets _paddingOf(BuildContext context, Size size, SketchThemeData theme) {
  final edge = MediaQuery.paddingOf(context);
  final wide = size.width > _wideFrom;
  final side = wide ? 84.0 : 0.0;
  return EdgeInsets.fromLTRB(
    math.max(side, edge.left),
    edge.top + _barHeight(context, theme) + SketchSpacing.regular,
    math.max(side, edge.right),
    edge.bottom + _small(wide).height + 3 * SketchSpacing.regular,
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
    final theme = SketchTheme.of(context);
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
    final paper = layered.backgroundColor ?? c.paper;
    final still = rawReduceMotionOf(context);
    // The bar and the row fade in as the viewer opens and go when they are not
    // wanted.
    Widget shown(Widget child, {double from = 0}) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: SketchSpringValue(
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
    Widget key(String label, RawGlyph glyph, VoidCallback? press) =>
        SketchTooltip(
          message: label,
          child: SketchIconButton(
            onPressed: press,
            icon: sketchGlyph(context, glyph),
            semanticLabel: label,
          ),
        );
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: ColoredBox(color: paper),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            from: -SketchSpacing.regular,
            // Zoomed in, a picture goes under the bar.
            ColoredBox(
              color: paper,
              child: SketchRule(
                color: c.hairline,
                seed: 0x76696577,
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
                        start: SketchSpacing.regular,
                        end: SketchSpacing.small,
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
                                      style: theme.textTheme.section
                                          .merge(layered.textStyle)
                                          .copyWith(
                                            color:
                                                layered.foregroundColor ??
                                                c.text,
                                          ),
                                    ),
                                  if (place.isNotEmpty)
                                    Text(
                                      place,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall.copyWith(
                                        color: c.textMuted,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: SketchSpacing.small),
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
        ),
        if (details.hasMouse && wide && details.count > 1) ...[
          PositionedDirectional(
            start: SketchSpacing.regular + 4,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                key(
                  words.previousImageTooltip,
                  RawGlyph.chevronStart,
                  details.previous,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: SketchSpacing.regular + 4,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                key(words.nextImageTooltip, RawGlyph.chevronEnd, details.next),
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
              from: SketchSpacing.regular,
              ColoredBox(
                color: paper,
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

// The images small, in a row; the one shown is framed in the accent, and is kept
// in view.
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
  static const double _gap = SketchSpacing.small;
  static const double _pad = SketchSpacing.regular;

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
    final theme = SketchTheme.of(context);
    final details = widget.details;
    final words = RawWidgetsLocalizations.of(context);
    final face = _pictureFrame(theme, const RawStyleOf([], {}));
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
                  face: face,
                  room: const EdgeInsets.all(3),
                  seed: sketchSeed('small $i'),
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
        Text(words.imageErrorLabel, textAlign: TextAlign.center),
        const SizedBox(height: SketchSpacing.medium),
        SketchButton(onPressed: retry, child: Text(words.retryButtonLabel)),
      ],
    );
  }
}
