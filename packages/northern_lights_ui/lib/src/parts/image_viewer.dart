import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/touch.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'progress.dart' show AuroraSpinner;
import 'scroll_area.dart' show AuroraFocusFrame;
import 'tooltip.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

// From this width on there is room for keys beside a picture.
const double _wideFrom = 700;

/// A small picture that opens the image viewer at itself: one of [images],
/// as large as the box it is given. A pointer brings out the colours in its
/// edge.
///
/// The viewer opens out of it, and closes into the small picture of the image
/// shown last.
///
/// ```dart
/// const AspectRatio(
///   aspectRatio: 3 / 2,
///   child: AuroraThumbnail(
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
class AuroraThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const AuroraThumbnail({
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

  /// Its look over [AuroraThemeData.mediaStyle]: the light and the corner.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).mediaStyle];
    final radius =
        RawStyleOf(
          layers,
          const {},
        ).borderRadius?.resolve(Directionality.of(context)).topLeft.x ??
        16;
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: BorderRadius.circular(radius),
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showAuroraImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      builder: (context, states, picture) => AuroraTouch(
        child: _Picture(
          part: AuroraPart(context, layers, states),
          radius: radius,
          child: child ?? picture,
        ),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

// A picture with the light in its own edge: drawn over it, where a pointer is,
// and from below in the one shown.
class _Picture extends StatelessWidget {
  const _Picture({
    required this.part,
    required this.radius,
    this.chosen = false,
    required this.child,
  });

  final AuroraPart part;
  final double radius;
  final bool chosen;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    // A thin line alone is lost on a photo, so the focus lights it as well.
    final focused = part.isFocused;
    final lit = chosen || focused;
    final lined = focused || chosen && part.isPlain;
    return Stack(
      fit: StackFit.expand,
      children: [
        RawClipRRect(borderRadius: BorderRadius.circular(radius), child: child),
        IgnorePointer(
          child: AuroraFocusFrame(
            part: part,
            radius: radius,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(
                  color: lined
                      ? c.ink
                      : c.isDark
                      ? const Color(0x1CFFFFFF)
                      : const Color(0x14000000),
                  width: lined ? 2 : 1,
                ),
              ),
              child: part.surface(
                AuroraFace(
                  // Nothing but light, so the picture stays as it is.
                  fill: c.raised.withValues(alpha: 0),
                  bare: true,
                  hairline: 0,
                  radius: radius,
                  flare: lit && !part.isPlain
                      ? AuroraFlare(width: 0.94, height: focused ? 46 : 18)
                      : null,
                ),
                rim: false,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Shows [images] over the whole app, one at a time, from the [initialIndex]th
/// on: turned with a swipe or the arrow keys, zoomed with a pinch, a double tap
/// or the wheel, put away with a pull, Escape, Space or its button. Completes with
/// the index of the image shown last.
///
/// The images stand on the page's own grey under their title, with the buttons beside it,
/// and over a row with all of them small, the one shown lit from below. It opens out of the
/// image's [AuroraThumbnail], where one is on the page, and closes into that of
/// the image shown last. [actionsBuilder] adds buttons at the top (share,
/// delete) for the image shown.
///
/// ```dart
/// showAuroraImageViewer(
///   context,
///   images: photos,
///   actionsBuilder: (context, index) => [
///     AuroraIconButton.plain(
///       icon: const AuroraIcon(AuroraIcons.upload),
///       semanticLabel: 'Share',
///       onPressed: () => share(photos[index]),
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
Future<int?> showAuroraImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget own(WidgetBuilder build) => themes.wrap(
    Builder(
      builder: (context) => DefaultTextStyle(
        style: AuroraTheme.of(context).textTheme.body
            .copyWith(color: AuroraTheme.of(context).colors.ink),
        child: build(context),
      ),
    ),
  );
  final theme = AuroraTheme.of(context);
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      paddingOf: (context, size) => _paddingOf(context, size, theme),
      loadingBuilder: (context, progress) =>
          own((context) => const AuroraSpinner(size: 30)),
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
double _barHeight(BuildContext context, AuroraThemeData theme) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) =>
      scaler.scale(style.fontSize ?? 15) * (style.height ?? 1.4);
  return math.max(
    60,
    line(theme.textTheme.bodyStrong) + line(theme.textTheme.secondary) + 16,
  );
}

Size _small(bool wide) => wide ? const Size(66, 48) : const Size(54, 40);

EdgeInsets _paddingOf(BuildContext context, Size size, AuroraThemeData theme) {
  final edge = MediaQuery.paddingOf(context);
  final wide = size.width > _wideFrom;
  final side = wide ? 84.0 : 0.0;
  return EdgeInsets.fromLTRB(
    math.max(side, edge.left),
    edge.top + _barHeight(context, theme) + 16,
    math.max(side, edge.right),
    edge.bottom + _small(wide).height + 52,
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
    final theme = AuroraTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final wide = MediaQuery.sizeOf(context).width > _wideFrom;
    final image = details.image;
    final place = [
      if (details.count > 1)
        words.positionLabel(details.index + 1, details.count),
      ?image.caption,
    ].join(' · ');
    final still = rawReduceMotionOf(context);
    // The bar and the row come in as the viewer opens and go when they are not
    // wanted.
    Widget shown(Widget child, {double from = 0}) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: details.showsControls ? 1 : 0),
          duration: RawMotion.durationOf(
            const RawMotion.timed(duration: Duration(milliseconds: 220)),
            mode: RawMotionScope.of(context),
          ),
          curve: Curves.easeOutCubic,
          builder: (context, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, still ? 0 : from * (1 - t)),
              child: child,
            ),
          ),
          child: child,
        ),
      ),
    );
    // Bare in the bar, with a face beside a picture.
    Widget button(
      String label,
      RawGlyph glyph,
      VoidCallback? press, {
      bool raised = false,
    }) {
      final icon = AuroraTheme.glyph(context, glyph);
      final style = theme.imageViewerStyle;
      return AuroraTooltip(
        message: label,
        child: raised
            ? AuroraIconButton(
                icon: icon,
                semanticLabel: label,
                onPressed: press,
                style: style,
              )
            : AuroraIconButton.plain(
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
          child: ColoredBox(color: c.ground),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            from: -12,
            // Zoomed in, a picture goes under the bar.
            ColoredBox(
              color: c.ground,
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
                      start: 16,
                      end: 10,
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
                                    style: theme.textTheme.bodyStrong.copyWith(
                                      color: c.ink,
                                    ),
                                  ),
                                if (place.isNotEmpty)
                                  Text(
                                    place,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.secondary.copyWith(
                                      color: c.inkMuted,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ...?actionsBuilder?.call(context, details.index),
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
        if (details.count > 1)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: shown(
              from: 12,
              ColoredBox(
                color: c.ground,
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

// The images small, in a row, the one shown lit from below and kept in view.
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
  static const double _gap = 12, _pad = 18;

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
                // The others step back from the one shown.
                builder: (context, states, _) => AuroraTouch(
                  child: AnimatedOpacity(
                    opacity: chosen || states.isNotEmpty ? 1 : 0.55,
                    duration: const Duration(milliseconds: 180),
                    child: _Picture(
                      part: AuroraPart(context, [
                        AuroraTheme.of(context).mediaStyle,
                      ], states),
                      radius: 10,
                      chosen: chosen,
                      child: details.thumbnail(i),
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
        const SizedBox(height: 12),
        AuroraButton(onPressed: retry, child: Text(words.retryButtonLabel)),
      ],
    );
  }
}
