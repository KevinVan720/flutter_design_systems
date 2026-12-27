// Images over the whole screen, one at a time, on the wall, and the small pictures that open them.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'controls.dart'
    show NeumorphicButton, NeumorphicIconButton, NeumorphicTapSurface;
import 'frames.dart';
import 'helpers/corners.dart';
import 'helpers/icon_slot.dart';
import 'helpers/moulded.dart';
import 'raised.dart' show NeumorphicTooltip;
import 'shapes.dart';
import 'tell.dart' show NeumorphicCircularProgressIndicator;
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

// From this width on there is room for keys beside a picture.
const double _wideFrom = 700;

// The wall round the slabs, and the rim round a picture.
const double _off = 16, _rim = 5;

/// A small picture that opens the image viewer at itself: one of [images], in a raised rim as large as the box it is
/// given.
///
/// The viewer opens out of it, and closes into the small picture of the image shown last.
///
/// ```dart
/// const AspectRatio(aspectRatio: 3 / 2, child: NeumorphicThumbnail(images: [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')], index: 0))
/// ```
class NeumorphicThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const NeumorphicThumbnail({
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

  /// An optional externally owned focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// The part's own style, over the theme's [NeumorphicThemeData.mediaStyle]: its rim's face, outline and relief, and as
  /// `padding` how wide it is.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `depth` and `shadows`.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([style, t.mediaStyle], const {});
    final shape = neumorphicCut(
      context,
      look,
      t.shapes.corner(t.shapes.control),
    );
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: BorderRadius.circular(
        shape is NeumorphicRoundedBorder ? shape.radius : 0,
      ),
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showNeumorphicImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      builder: (context, states, picture) => _Framed(
        states: states,
        shape: shape,
        rim:
            look.padding(Directionality.of(context)) ??
            const EdgeInsets.all(_rim),
        style: neumorphicSurfaceStyle([style, t.mediaStyle]),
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
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// A picture let into a raised rim. The one shown in the viewer's row lies in a groove instead, whose floor is the
// pigment: pressed in means on.
class _Framed extends StatelessWidget {
  const _Framed({
    required this.states,
    required this.shape,
    required this.rim,
    this.style,
    this.shown = false,
    this.reach = 1,
    required this.child,
  });

  final Set<WidgetState> states;
  final OutlinedBorder shape;
  final EdgeInsets rim;
  final NeumorphicStyle? style;
  final bool shown;
  final double reach;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    return NeumorphicTapSurface(
      states: states,
      shape: shape,
      focusReach: reach,
      padToTarget: false,
      child: NeumorphicSurface(
        cast: shown
            ? NeumorphicSurfaceLevel.groove
            : NeumorphicSurfaceLevel.part,
        shape: shape,
        style: NeumorphicStyle.layered([
          if (shown)
            NeumorphicStyle(backgroundColor: WidgetStatePropertyAll(c.mark)),
          NeumorphicStyle(padding: WidgetStatePropertyAll(rim)),
          style,
        ]),
        child: ClipPath(
          clipper: ShapeBorderClipper(
            shape: NeumorphicShapes.inset(shape, rim.left),
            textDirection: Directionality.of(context),
          ),
          // The well's floor shows where no picture came.
          child: ColoredBox(color: c.wellStart, child: child),
        ),
      ),
    );
  }
}

/// Shows [images] over the whole app, one at a time, from the [initialIndex]th on: turned with a swipe or the arrow
/// keys, zoomed with a pinch, a double tap or the wheel, put away with a pull, Escape, Space or its key. Completes with
/// the index of the image shown last.
///
/// The images stand before the bare wall, under a raised slab with their title and the keys, and over one with all of
/// them small. It opens out of the image's [NeumorphicThumbnail], where one is on the page, and closes into that of the
/// image shown last. [actionsBuilder] adds keys at the top (share, delete) for the image shown.
///
/// ```dart
/// showNeumorphicImageViewer(context, images: photos, actionsBuilder: (context, index) => [NeumorphicIconButton(const Icon(LucideIcons.share2), semanticLabel: 'Share', onPressed: () {})])
/// ```
Future<int?> showNeumorphicImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final t = NeumorphicTheme.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget dressed(Widget child) =>
      themes.wrap(DefaultTextStyle(style: t.textTheme.body, child: child));
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      paddingOf: (context, size) => _paddingOf(context, size, t),
      loadingBuilder: (context, progress) =>
          dressed(NeumorphicCircularProgressIndicator(value: progress)),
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

// The title slab's height: its words grow with the reader's text.
double _barHeight(BuildContext context, NeumorphicThemeData t) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) =>
      scaler.scale(style.fontSize ?? 16) * (style.height ?? 1.4);
  return math.max(64, line(t.textTheme.title) + line(t.textTheme.caption) + 16);
}

Size _small(bool wide) => wide ? const Size(66, 50) : const Size(56, 44);

EdgeInsets _paddingOf(BuildContext context, Size size, NeumorphicThemeData t) {
  final edge = MediaQuery.paddingOf(context);
  final wide = size.width > _wideFrom;
  final side = wide ? 96.0 : 0.0;
  return EdgeInsets.fromLTRB(
    math.max(side, edge.left),
    edge.top + _barHeight(context, t) + 2.5 * _off,
    math.max(side, edge.right),
    edge.bottom + _small(wide).height + 2 * _Strip.pad + 2.5 * _off,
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
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final motion = NeumorphicMotion.of(context);
    final look = neumorphicStyleOf([t.imageViewerStyle], const {});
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
    // The slabs come with the viewer and go when they are not wanted.
    Widget shown(Widget child, {double from = 0}) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: details.showsControls ? 1 : 0),
          duration: motion.raise,
          curve: motion.standard,
          builder: (context, at, child) => Opacity(
            opacity: at.clamp(0, 1),
            child: Transform.translate(
              offset: still ? Offset.zero : Offset(0, from * (1 - at)),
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
      double size = 44,
    }) => NeumorphicTooltip(
      message: label,
      child: NeumorphicIconButton(
        neumorphicGlyph(context, glyph),
        semanticLabel: label,
        size: size,
        onPressed: press,
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: ColoredBox(color: look.backgroundColor ?? c.background),
        ),
        pictures,
        Positioned(
          left: _off + edge.left,
          right: _off + edge.right,
          top: _off + edge.top,
          child: shown(
            from: -_off,
            NeumorphicSurface(
              cast: NeumorphicSurfaceLevel.slab,
              style: _overPicture(details, t.imageViewerStyle),
              themeStyle: t.imageViewerStyle,
              outlined: true,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: _barHeight(context, t)),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 20, end: 10),
                  child: Row(
                    spacing: 10,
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
                                  style: t.textTheme.title
                                      .merge(look.textStyle)
                                      .copyWith(color: look.foregroundColor),
                                ),
                              if (place.isNotEmpty)
                                Text(
                                  place,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.textTheme.caption,
                                ),
                            ],
                          ),
                        ),
                      ),
                      ...?actionsBuilder?.call(context, details.index),
                      if (details.hasMouse) ...[
                        key(
                          words.zoomOutTooltip,
                          RawGlyph.remove,
                          details.zoomOut,
                        ),
                        key(words.zoomInTooltip, RawGlyph.add, details.zoomIn),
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
        if (details.hasMouse && wide && details.count > 1) ...[
          PositionedDirectional(
            start: 24,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                key(
                  words.previousImageTooltip,
                  RawGlyph.chevronStart,
                  details.previous,
                  size: 48,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: 24,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                key(
                  words.nextImageTooltip,
                  RawGlyph.chevronEnd,
                  details.next,
                  size: 48,
                ),
              ),
            ),
          ),
        ],
        if (details.count > 1)
          Positioned(
            left: _off + edge.left,
            right: _off + edge.right,
            bottom: _off + edge.bottom,
            child: Center(
              heightFactor: 1,
              child: shown(
                from: _off,
                _Strip(details: details, wide: wide),
              ),
            ),
          ),
      ],
    );
  }
}

// A zoomed picture runs under the slabs. The light they throw on a wall would
// glow on it, so they stand over it with their shade alone.
NeumorphicStyle? _overPicture(
  RawImageViewerDetails details,
  NeumorphicStyle? theme,
) => details.zoomOut == null || theme?.shadows != null
    ? null
    : const NeumorphicStyle(
        shadows: WidgetStatePropertyAll([
          BoxShadow(
            color: Color(0x66000000),
            offset: Offset(0, 6),
            blurRadius: 18,
          ),
        ]),
      );

// The images small, on a slab of their own; the one shown is kept in view.
class _Strip extends StatefulWidget {
  const _Strip({required this.details, required this.wide});

  static const double pad = 12;

  final RawImageViewerDetails details;
  final bool wide;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  final ScrollController _controller = ScrollController();

  Size get _size => _small(widget.wide);
  static const double _gap = 10, _pad = _Strip.pad;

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
    final motion = NeumorphicMotion.of(context);
    final position = _controller.position;
    final to =
        (widget.details.index * (_size.width + _gap) +
                _size.width / 2 +
                _pad -
                position.viewportDimension / 2)
            .clamp(position.minScrollExtent, position.maxScrollExtent);
    if (now || motion.travel == Duration.zero) {
      position.jumpTo(to);
    } else {
      position
          .animateTo(to, duration: motion.travel, curve: motion.standard)
          .ignore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final details = widget.details;
    final words = RawWidgetsLocalizations.of(context);
    final slab = t.shapes.corner(t.shapes.slab);
    final small = NeumorphicShapes.inset(slab, _pad);
    return NeumorphicSurface(
      cast: NeumorphicSurfaceLevel.slab,
      style: _overPicture(details, t.imageViewerStyle),
      themeStyle: t.imageViewerStyle,
      outlined: true,
      child: ClipPath(
        clipper: ShapeBorderClipper(
          shape: slab,
          textDirection: Directionality.of(context),
        ),
        child: SizedBox(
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
            itemBuilder: (context, i) => Align(
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox.fromSize(
                size: _size,
                child: RawButton(
                  onPressed: () => details.goTo(i),
                  semanticLabel:
                      details.images[i].semanticLabel ??
                      details.images[i].title ??
                      words.positionLabel(i + 1, details.count),
                  semanticSelected: i == details.index,
                  excludeSemantics: true,
                  builder: (context, states, _) => _Framed(
                    states: states,
                    shape: small,
                    rim: const EdgeInsets.all(3),
                    shown: i == details.index,
                    reach: .5,
                    child: details.thumbnail(i),
                  ),
                ),
              ),
            ),
          ),
        ),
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
        Text(
          words.imageErrorLabel,
          textAlign: TextAlign.center,
          style: NeumorphicTheme.of(context).textTheme.body,
        ),
        const SizedBox(height: 12),
        NeumorphicButton(onPressed: retry, child: Text(words.retryButtonLabel)),
      ],
    );
  }
}
