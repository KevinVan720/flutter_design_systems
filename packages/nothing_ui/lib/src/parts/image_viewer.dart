import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'dots.dart';
import 'ground.dart';
import 'tooltip.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

// From this width on there is room for buttons beside a picture.
const double _wideFrom = 700;

/// A small picture that opens the image viewer at itself: one of [images],
/// as large as the box it is given. It shrinks a little under a finger.
///
/// The viewer opens out of it, and closes into the small picture of the image
/// shown last.
///
/// ```dart
/// const AspectRatio(
///   aspectRatio: 3 / 2,
///   child: NothingThumbnail(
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
class NothingThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const NothingThumbnail({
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

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its look over [NothingThemeData.mediaStyle]: the corner.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).mediaStyle];
    final radius =
        NothingPart(
          context,
          layers,
          const {},
        ).look.borderRadius?.resolve(Directionality.of(context)) ??
        BorderRadius.circular(
          math.min(16, NothingTheme.of(context).corners.card),
        );
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: radius,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showNothingImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      builder: (context, states, picture) => _picture(
        NothingPart(context, const [], states),
        radius,
        child ?? picture,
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
      ..add(ObjectFlagProperty.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

// [picture] in its corners, with what a pointer and a press do to it.
Widget _picture(NothingPart part, BorderRadius radius, Widget picture) =>
    NothingShrink(
      pressed: part.isPressed,
      to: 0.95,
      child: NothingSurface(
        face: NothingFace(
          fill: const Color(0x00000000),
          corners: radius,
          focus: part.isFocused ? 1 : 0,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(borderRadius: radius, child: picture),
            NothingSurface(
              face: NothingFace(
                fill: const Color(0xFF000000).withValues(
                  alpha: part.isPressed
                      ? 0.2
                      : part.isHovered
                      ? 0.08
                      : 0,
                ),
                corners: radius,
              ),
              child: const SizedBox.expand(),
            ),
          ],
        ),
      ),
    );

/// Shows [images] over the whole app, one at a time, from the [initialIndex]th
/// on: turned with a swipe or the arrow keys, zoomed with a pinch, a double tap
/// or the wheel, put away with a pull, Escape, Space or the cross at the top.
/// Completes with the index of the image shown last.
///
/// The image stands on black, in the light look too, with its title at the top
/// and all of them small in a row at the foot. A finger's tap on it takes both
/// away. It opens out of the image's [NothingThumbnail], where one is on the
/// page, and closes into that of the image shown last. [actionsBuilder] puts a
/// row of buttons (share, delete) under the small ones for the image shown.
///
/// ```dart
/// showNothingImageViewer(
///   context,
///   images: photos,
///   actionsBuilder: (context, index) => [
///     NothingIconButton.plain(
///       icon: const NothingIcon(NothingIcons.share),
///       semanticLabel: 'Share',
///       onPressed: () => share(photos[index]),
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
Future<int?> showNothingImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(
    from: nothingThemesFrom(context),
    to: navigator.context,
  );
  Widget own(WidgetBuilder build) => themes.wrap(
    NothingOnFill(
      fill: _black,
      ink: const Color(0xFFF1F1F1),
      child: Builder(
        builder: (context) {
          final theme = NothingTheme.of(context);
          return IconTheme(
            data: IconThemeData(color: theme.colors.ink, size: 24),
            child: DefaultTextStyle(
              style: theme.textTheme.body,
              child: build(context),
            ),
          );
        },
      ),
    ),
  );
  final theme = NothingTheme.of(context);
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      spacing: 20,
      paddingOf: (context, size) =>
          _paddingOf(context, size, theme, hasActions: actionsBuilder != null),
      loadingBuilder: (context, progress) => own(
        (context) => NothingDotsAtWork(
          dot: 6,
          gap: 4.5,
          color: NothingTheme.of(context).colors.ink,
        ),
      ),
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

const Color _black = Color(0xFF000000);

// The room round the small pictures, and the buttons under them.
const double _row = 48, _actions = 56;

// The row at the top: its words grow with the reader's text.
double _topHeight(BuildContext context, NothingThemeData theme) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) =>
      scaler.scale(style.fontSize!) * (style.height ?? 1.3);
  return math.max(
    64,
    line(theme.textTheme.body) + line(theme.textTheme.secondary) + 20,
  );
}

// On a phone a picture has the whole screen, and the words lie over a tall one.
// In a wide window it stands between them.
EdgeInsets _paddingOf(
  BuildContext context,
  Size size,
  NothingThemeData theme, {
  required bool hasActions,
}) {
  final edge = MediaQuery.paddingOf(context);
  if (size.width <= _wideFrom) {
    return EdgeInsets.only(left: edge.left, right: edge.right);
  }
  return EdgeInsets.fromLTRB(
    math.max(84, edge.left),
    edge.top + _topHeight(context, theme) + 8,
    math.max(84, edge.right),
    edge.bottom +
        _Strip.heightIn(size.width) +
        (hasActions ? _actions : 0) +
        28,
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
    final theme = NothingTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final width = MediaQuery.sizeOf(context).width;
    final wide = width > _wideFrom;
    final image = details.image;
    final place = [
      if (details.count > 1)
        words.positionLabel(details.index + 1, details.count),
      ?image.caption,
    ].join(' · ');
    final actions = actionsBuilder?.call(context, details.index) ?? const [];
    // The words come in as the viewer opens and go when they are not wanted.
    Widget shown(Widget child) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: AnimatedOpacity(
          opacity: details.showsControls ? 1 : 0,
          duration: Duration(
            milliseconds: rawReduceMotionOf(context) ? 80 : 180,
          ),
          child: child,
        ),
      ),
    );
    // A tall or a zoomed picture is darker under them.
    Widget shade({required bool top, required Widget child}) => DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: top ? Alignment.topCenter : Alignment.bottomCenter,
          end: top ? Alignment.bottomCenter : Alignment.topCenter,
          colors: const [
            Color(0xB3000000),
            Color(0x73000000),
            Color(0x00000000),
          ],
          stops: const [0, 0.55, 1],
        ),
      ),
      child: child,
    );
    Widget button(
      String label,
      RawGlyph glyph,
      VoidCallback? press, {
      bool disc = false,
    }) {
      final icon = NothingTheme.glyph(context, glyph);
      final style = theme.imageViewerStyle;
      return NothingTooltip(
        message: label,
        // Its disc stands out from a zoomed picture under it.
        child: disc
            ? NothingGround.card(
                child: NothingIconButton(
                  icon: icon,
                  semanticLabel: label,
                  onPressed: press,
                  style: style,
                ),
              )
            : NothingIconButton.plain(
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
        FadeTransition(
          opacity: details.presence,
          child: const ColoredBox(color: _black, child: SizedBox.expand()),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            shade(
              top: true,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 12, 20)
                    .add(
                      EdgeInsets.only(
                        left: edge.left,
                        right: edge.right,
                        top: edge.top,
                      ),
                    ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: _topHeight(context, theme),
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
                      const SizedBox(width: 12),
                      if (details.hasMouse) ...[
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
                      button(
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
                  disc: true,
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
                  disc: true,
                ),
              ),
            ),
          ),
        ],
        if (details.count > 1 || actions.isNotEmpty)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: shown(
              shade(
                top: false,
                child: Padding(
                  padding: EdgeInsets.only(
                    left: edge.left,
                    right: edge.right,
                    top: 20,
                    bottom: edge.bottom + 20,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (details.count > 1) _Strip(details: details),
                      if (actions.isNotEmpty)
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: _actions,
                            maxWidth: actions.length * 100,
                          ),
                          child: Row(
                            children: [
                              for (final action in actions)
                                Expanded(child: Center(child: action)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// All the pictures small, in a row that runs as the large one is turned: the one
// shown stays in the middle, square and a little apart from the others.
class _Strip extends StatelessWidget {
  const _Strip({required this.details});

  final RawImageViewerDetails details;

  // Larger in a wide window.
  static double _scaleIn(double width) => width > _wideFrom ? 1.5 : 1;

  static double heightIn(double width) => _row * _scaleIn(width);

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final scale = _scaleIn(MediaQuery.sizeOf(context).width);
    final tall = 32 * scale, slim = 24 * scale;
    final step = slim + 3 * scale, apart = 16 * scale;
    final part = NothingPart(context, const [], const {});
    final radius = BorderRadius.circular(
      math.min(part.corners.inner, slim / 2),
    );
    return SizedBox(
      height: _row * scale,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: details.index.toDouble()),
        duration: rawReduceMotionOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 260),
        curve: nothingEase,
        builder: (context, at, _) => LayoutBuilder(
          builder: (context, box) {
            final middle = box.maxWidth / 2;
            final past = (middle / step).ceil() + 1;
            final first = math.max(0, at.floor() - past);
            final last = math.min(details.count - 1, at.ceil() + past);
            return ClipRect(
              child: Stack(
                children: [
                  for (var i = first; i <= last; i++)
                    if (_place(i - at, step, apart) case final from)
                      PositionedDirectional(
                        key: ValueKey(i),
                        start:
                            middle +
                            from -
                            (_wide(i - at, slim, tall) + 3 * scale) / 2,
                        top: 0,
                        bottom: 0,
                        width: _wide(i - at, slim, tall) + 3 * scale,
                        child: RawButton(
                          onPressed: () => details.goTo(i),
                          semanticLabel:
                              details.images[i].semanticLabel ??
                              details.images[i].title ??
                              words.positionLabel(i + 1, details.count),
                          semanticSelected: i == details.index,
                          excludeSemantics: true,
                          builder: (context, states, _) => Center(
                            child: SizedBox(
                              width: _wide(i - at, slim, tall),
                              height: tall,
                              child: _picture(
                                NothingPart(context, const [], states),
                                radius,
                                details.thumbnail(i),
                              ),
                            ),
                          ),
                        ),
                      ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // How far one stands from the middle, [away] places from the one shown.
  static double _place(double away, double step, double apart) =>
      away * step + away.clamp(-1.0, 1.0) * apart;

  static double _wide(double away, double slim, double tall) =>
      tall + (slim - tall) * math.min(1, away.abs());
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
        const SizedBox(height: 14),
        NothingButton(onPressed: retry, child: Text(words.retryButtonLabel)),
      ],
    );
  }
}
