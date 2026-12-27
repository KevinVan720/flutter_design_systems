import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../face/surface.dart';
import '../face/touch.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'progress.dart' show HyperSpinner;
import 'tooltip.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

// From this width on there is room for buttons beside a picture.
const double _wideFrom = 700;

/// A small picture that opens the image viewer at itself: one of [images],
/// as large as the box it is given. It sinks a little under a finger.
///
/// The viewer opens out of it, and closes into the small picture of the image
/// shown last.
///
/// ```dart
/// const AspectRatio(
///   aspectRatio: 3 / 2,
///   child: HyperThumbnail(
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
class HyperThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const HyperThumbnail({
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

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// Its look over [HyperThemeData.mediaStyle]: the levers and the corner.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).mediaStyle];
    final rest = HyperPart(context, layers, const {});
    final radius =
        rest.look.borderRadius?.resolve(rest.direction).topLeft.x ??
        20 * rest.feel.corners!;
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: BorderRadius.circular(radius),
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showHyperImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      builder: (context, states, picture) {
        final part = HyperPart(context, layers, states);
        final clear = part.colors.wash.withValues(alpha: 0);
        return HyperTouch(
          child: HyperSurface(
            states: states,
            feel: part.feel,
            washes: false,
            sink: 0.96,
            face: HyperFace(fill: clear, radius: radius),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(radius),
                  child: child ?? picture,
                ),
                // The darker grey of a press lies over the picture.
                HyperSurface(
                  states: states,
                  feel: part.feel,
                  wash: const Color(0xFF000000),
                  face: HyperFace(
                    fill: clear,
                    radius: radius,
                    line: part.isFocused ? 1 : 0,
                  ),
                  child: const SizedBox.expand(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('images', images.length))
      ..add(IntProperty('index', index))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows [images] over the whole app, one at a time, from the [initialIndex]th
/// on: turned with a swipe or the arrow keys, zoomed with a pinch, a double tap
/// or the wheel, put away with a pull, Escape, Space or the arrow at the top.
/// Completes with the index of the image shown last.
///
/// The image stands on white, in the dark look on black, with its title in a
/// bar of glass at the top. A finger's tap on it takes the bars away and the
/// ground goes black. It opens out of the image's [HyperThumbnail], where one is
/// on the page, and closes into that of the image shown last. [actionsBuilder]
/// fills a bar at the foot with buttons (share, delete) for the image shown.
///
/// ```dart
/// showHyperImageViewer(
///   context,
///   images: photos,
///   actionsBuilder: (context, index) => [
///     HyperIconButton.plain(
///       icon: const HyperIcon(HyperIcons.share),
///       semanticLabel: 'Share',
///       onPressed: () => share(photos[index]),
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
Future<int?> showHyperImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget own(WidgetBuilder build) => themes.wrap(
    HyperGround(
      kind: HyperGroundKind.page,
      child: Builder(
        builder: (context) => DefaultTextStyle(
          style: HyperTheme.of(context).textTheme.body,
          child: build(context),
        ),
      ),
    ),
  );
  final theme = HyperTheme.of(context);
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      spacing: 20,
      paddingOf: (context, size) =>
          _paddingOf(context, size, theme, hasActions: actionsBuilder != null),
      loadingBuilder: (context, progress) =>
          own((context) => const HyperSpinner(size: 30)),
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

// The bar's height: its words grow with the reader's text.
double _barHeight(BuildContext context, HyperThemeData theme) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) => scaler.scale(style.fontSize!) * style.height!;
  return math.max(
    60,
    line(theme.textTheme.title) + line(theme.textTheme.secondary) + 12,
  );
}

// The bar at the foot, and the room under it.
const double _foot = 56, _underFoot = 20;

// On a phone a picture has the whole screen, as high as it is, and the bars lie
// over a tall one. In a wide window it stands between them.
EdgeInsets _paddingOf(
  BuildContext context,
  Size size,
  HyperThemeData theme, {
  required bool hasActions,
}) {
  final edge = MediaQuery.paddingOf(context);
  if (size.width <= _wideFrom) {
    return EdgeInsets.only(left: edge.left, right: edge.right);
  }
  return EdgeInsets.fromLTRB(
    math.max(84, edge.left),
    edge.top + _barHeight(context, theme) + 16,
    math.max(84, edge.right),
    edge.bottom + (hasActions ? _foot + _underFoot + 20 : 32),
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
    final theme = HyperTheme.of(context);
    final part = HyperPart(context, [theme.imageViewerStyle], const {});
    final c = part.colors;
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final wide = MediaQuery.sizeOf(context).width > _wideFrom;
    final image = details.image;
    final place = [
      if (details.count > 1)
        words.positionLabel(details.index + 1, details.count),
      ?image.caption,
    ].join(' · ');
    final actions = actionsBuilder?.call(context, details.index) ?? const [];
    // A little lighter than the ground, which is what shows of them on it.
    final bar = c.isDark
        ? Color.lerp(c.page, c.wash, 0.1)!.withValues(alpha: 0.78)
        : c.card.withValues(alpha: 0.82);
    // The bars come in as the viewer opens and go when they are not wanted.
    Widget shown(Widget child) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: HyperSprung(
          value: details.showsControls ? 1 : 0,
          motion: HyperMotion.colour,
          effects: true,
          builder: (context, t, child) =>
              Opacity(opacity: t.clamp(0, 1), child: child),
          child: child,
        ),
      ),
    );
    Widget button(
      String label,
      RawGlyph glyph,
      VoidCallback? press, {
      bool raised = false,
    }) {
      final icon = HyperTheme.glyph(context, glyph);
      final style = theme.imageViewerStyle;
      return HyperTooltip(
        message: label,
        child: raised
            ? HyperIconButton(
                icon: icon,
                semanticLabel: label,
                onPressed: press,
                style: style,
              )
            : HyperIconButton.plain(
                icon: icon,
                semanticLabel: label,
                onPressed: press,
                style: style,
              ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        _Backdrop(details: details, color: c.isDark ? c.page : c.card),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            HyperSurface(
              // From side to side, so without a rim.
              feel: part.feel.copyWith(
                glass: part.feel.glass!.copyWith(rim: 0, bend: 0),
              ),
              face: HyperFace(
                fill: bar,
                material: HyperMaterial.glass,
                radius: 0,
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
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: [
                        button(
                          words.closeButtonLabel,
                          RawGlyph.back,
                          details.close,
                        ),
                        const SizedBox(width: 6),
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
                                    style: theme.textTheme.title,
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
                        if (details.hasMouse) ...[
                          const SizedBox(width: 6),
                          button(
                            words.zoomOutTooltip,
                            RawGlyph.remove,
                            details.zoomOut,
                          ),
                          button(
                            words.zoomInTooltip,
                            RawGlyph.add,
                            details.zoomIn,
                          ),
                        ],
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
            start: 20,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                button(
                  words.previousImageTooltip,
                  RawGlyph.chevronStart,
                  details.previous,
                  raised: true,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: 20,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                button(
                  words.nextImageTooltip,
                  RawGlyph.chevronEnd,
                  details.next,
                  raised: true,
                ),
              ),
            ),
          ),
        ],
        if (actions.isNotEmpty)
          Positioned(
            left: math.max(24, edge.left),
            right: math.max(24, edge.right),
            bottom: edge.bottom + _underFoot,
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: actions.length * 78 + 12),
                child: shown(
                  HyperSurface(
                    feel: part.feel,
                    face: HyperFace(
                      fill: bar,
                      material: HyperMaterial.glass,
                      radius: part.feel.corners == 0 ? 0 : 100,
                      edge: c.wash.withValues(alpha: c.isDark ? 0.1 : 0.05),
                      edgeWidth: 0.8,
                      lift: HyperLift.low,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: _foot),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          children: [
                            for (final action in actions)
                              Expanded(
                                child: Center(
                                  // They keep clear of the bar's edge in large
                                  // text.
                                  child: MediaQuery.withClampedTextScaling(
                                    maxScaleFactor: 1.4,
                                    child: action,
                                  ),
                                ),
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
      ],
    );
  }
}

// What a picture stands on: black once a tap has taken the bars away.
class _Backdrop extends StatefulWidget {
  const _Backdrop({required this.details, required this.color});

  final RawImageViewerDetails details;
  final Color color;

  @override
  State<_Backdrop> createState() => _BackdropState();
}

class _BackdropState extends State<_Backdrop> {
  bool _bare = false;

  @override
  void didUpdateWidget(_Backdrop old) {
    super.didUpdateWidget(old);
    if (widget.details.showsControls) {
      _bare = false;
    } else if (old.details.showsControls) {
      // The bars go as a picture is pulled away too, and there the page comes
      // through.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || widget.details.showsControls) return;
        if (widget.details.presence.value >= 1) setState(() => _bare = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: widget.details.presence,
    child: HyperSprung(
      value: _bare ? 1 : 0,
      motion: HyperMotion.colour,
      effects: true,
      builder: (context, t, _) => ColoredBox(
        color: Color.lerp(
          widget.color,
          const Color(0xFF000000),
          t.clamp(0, 1),
        )!,
        child: const SizedBox.expand(),
      ),
    ),
  );
}

// What stands in the place of a picture that did not load.
class _Failed extends StatelessWidget {
  const _Failed({required this.retry});

  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    return HyperGround(
      kind: HyperGroundKind.sheet,
      child: HyperSurface(
        face: HyperFace(
          fill: theme.colors.sheet,
          radius: 24,
          smooth: HyperFace.softer,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(words.imageErrorLabel, textAlign: TextAlign.center),
              const SizedBox(height: 14),
              HyperButton(
                onPressed: retry,
                size: HyperButtonSize.medium,
                child: Text(words.retryButtonLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
