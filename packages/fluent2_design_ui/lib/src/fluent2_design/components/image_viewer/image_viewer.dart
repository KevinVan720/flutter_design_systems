/// Images over the whole screen, one at a time, between a command bar and a
/// filmstrip.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../icons.dart';
import '../../parts/corners.dart';
import '../../parts/relief.dart';
import '../../parts/windows.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../feedback/spinner.dart';
import '../pressable/pressable.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

// From this width on there is room for buttons beside a picture.
const double _wideFrom = 700;

/// A small picture that opens the image viewer at itself: one of [images], as
/// large as the box it is given.
///
/// The viewer opens out of it, and closes into the small picture of the image
/// shown last.
///
/// ```dart
/// const AspectRatio(aspectRatio: 3 / 2, child: Fluent2Thumbnail(images: [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')], index: 0))
/// ```
class Fluent2Thumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const Fluent2Thumbnail({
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

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// This picture's style, over `components.image`.
  /// It reads `fill` (what is under the picture), `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `depth` and `shadows`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final look = Fluent2StyleOf([style, t.components.image], const {});
    final shape =
        look.outline(t, RawCorner.small) ??
        t.shapeScheme.corners.border(RawCorner.small);
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: BorderRadius.circular(
        fluent2CornerOf(shape, 0, t.radiusMedium),
      ),
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showFluent2ImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      builder: (context, states, picture) => Container(
        decoration: RawShapeDecoration(
          shape: shape.copyWith(side: BorderSide.none),
          shadows: fluent2Shadows(look, null),
        ),
        // Fluent's stroke over the picture's edge, a step stronger under the
        // pointer; the keyboard's own in its place.
        foregroundDecoration: states.contains(WidgetState.focused)
            ? null
            : ShapeDecoration(
                color: states.contains(WidgetState.pressed)
                    ? t.colors.neutralForeground1.withValues(alpha: .12)
                    : null,
                shape: shape.copyWith(
                  side: fluent2Border(
                    t,
                    look,
                    states.contains(WidgetState.hovered)
                        ? t.colors.neutralStrokeAccessible
                        : t.colors.neutralStroke1,
                  ),
                ),
              ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipPath(
              clipper: ShapeBorderClipper(
                shape: shape,
                textDirection: Directionality.of(context),
              ),
              child: ColoredBox(
                color: look.backgroundColor ?? t.surfaceAlt,
                child: child ?? picture,
              ),
            ),
            if (states.contains(WidgetState.focused))
              IgnorePointer(child: Fluent2FocusRing(shape: shape)),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawViewerImage>('images', images))
      ..add(IntProperty('index', index))
      ..add(DiagnosticsProperty<Widget>('child', child, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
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
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}

/// Shows [images] over the whole app, one at a time, from the [initialIndex]th
/// on: turned with a swipe or the arrow keys, zoomed with a pinch, a double tap
/// or the wheel, put away with a pull, Escape, Space or its button. Completes
/// with the index of the image shown last.
///
/// The images stand on the page's background, between a command bar with
/// their words and buttons and a filmstrip of all of them. It opens out of the image's
/// [Fluent2Thumbnail], where one is on the page, and closes into that of the
/// image shown last. [actionsBuilder] adds buttons to the bar (share, delete)
/// for the image shown.
///
/// ```dart
/// showFluent2ImageViewer(context, images: photos, actionsBuilder: (context, index) => [Fluent2IconButton(const Icon(LucideIcons.share), semanticLabel: 'Share', onPressed: () {})])
/// ```
Future<int?> showFluent2ImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final t = context.fluent2Theme;
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget dressed(Widget child) => themes.wrap(
    DefaultTextStyle(
      style: t.body1.c(t.colors.neutralForeground1),
      child: child,
    ),
  );
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      paddingOf: (context, size) => _paddingOf(context, size, t),
      loadingBuilder: (context, progress) => dressed(
        Fluent2Spinner(size: Fluent2SpinnerSize.small, value: progress),
      ),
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

// The command bar's height: its words grow with the reader's text.
double _barHeight(BuildContext context, Fluent2ThemeData t) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) =>
      scaler.scale(style.fontSize ?? 14) * (style.height ?? 1.43);
  return math.max(48, line(t.body1Strong) + line(t.caption1) + t.spacing.m);
}

double _thumbHeight(bool wide) => wide ? 40 : 34;

EdgeInsets _paddingOf(BuildContext context, Size size, Fluent2ThemeData t) {
  final edge = MediaQuery.paddingOf(context);
  final wide = size.width > _wideFrom;
  final side = wide ? 72.0 : 0.0;
  return EdgeInsets.fromLTRB(
    math.max(side, edge.left),
    edge.top + _barHeight(context, t) + (wide ? t.spacing.l : 0),
    math.max(side, edge.right),
    edge.bottom +
        _thumbHeight(wide) +
        2 * t.spacing.s +
        (wide ? t.spacing.l : 0),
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
    final t = context.fluent2Theme;
    final c = t.colors;
    final look = Fluent2StyleOf([t.components.imageViewer], const {});
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final wide = MediaQuery.sizeOf(context).width > _wideFrom;
    final image = details.image;
    final place = [
      if (details.count > 1)
        words.positionLabel(details.index + 1, details.count),
      ?image.caption,
    ].join(' · ');
    final bar = look.backgroundColor ?? c.neutralBackground1;
    final line = fluent2Border(t, look, c.neutralStroke2);
    // The bars slide off the screen when they are not wanted, and in as the
    // viewer opens.
    Widget shown(Widget child, {required double from}) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: details.showsControls ? 1 : 0),
          duration: Fluent2Motion.of(context, t.motion.normal),
          curve: t.motion.decelerateMid,
          child: child,
          builder: (context, in_, child) => Opacity(
            opacity: in_,
            child: Transform.translate(
              offset: Offset(0, from * (1 - in_)),
              child: child,
            ),
          ),
        ),
      ),
    );
    Widget button(
      String label,
      IconData icon,
      VoidCallback? press, {
      bool overPicture = false,
    }) => Fluent2IconButton(
      Icon(icon),
      semanticLabel: label,
      appearance: overPicture
          ? Fluent2ButtonAppearance.secondary
          : Fluent2ButtonAppearance.subtle,
      shape: overPicture ? Fluent2ButtonShape.circular : null,
      onPressed: press,
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: ColoredBox(color: fluent2SolidBackground(t)),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            from: -t.spacing.s,
            DecoratedBox(
              decoration: BoxDecoration(
                color: bar,
                border: Border(bottom: line),
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  t.spacing.l,
                  edge.top,
                  t.spacing.s,
                  0,
                ),
                child: SizedBox(
                  height: _barHeight(context, t),
                  child: Row(
                    spacing: t.spacing.xs,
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
                                  style: t.body1Strong
                                      .merge(look.textStyle)
                                      .c(
                                        look.foregroundColor ??
                                            c.neutralForeground1,
                                      ),
                                ),
                              if (place.isNotEmpty)
                                Text(
                                  place,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.caption1
                                      .figuresIn(t)
                                      .c(c.neutralForeground3),
                                ),
                            ],
                          ),
                        ),
                      ),
                      ...?actionsBuilder?.call(context, details.index),
                      if (details.hasMouse) ...[
                        button(
                          words.zoomOutTooltip,
                          Fluent2Icons.subtract,
                          details.zoomOut,
                        ),
                        button(
                          words.zoomInTooltip,
                          Fluent2Icons.add,
                          details.zoomIn,
                        ),
                      ],
                      button(
                        words.closeButtonLabel,
                        Fluent2Icons.dismiss,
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
            start: t.spacing.xl,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                from: 0,
                button(
                  words.previousImageTooltip,
                  Fluent2Icons.chevronLeft,
                  details.previous,
                  overPicture: true,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: t.spacing.xl,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                from: 0,
                button(
                  words.nextImageTooltip,
                  Fluent2Icons.chevronRight,
                  details.next,
                  overPicture: true,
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
              from: t.spacing.s,
              DecoratedBox(
                decoration: BoxDecoration(
                  color: bar,
                  border: Border(top: line),
                ),
                child: Padding(
                  padding: EdgeInsets.only(bottom: edge.bottom),
                  child: _Filmstrip(details: details, wide: wide),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// All the images small, in the lower bar; the one shown is framed in the
// brand, and is kept in view.
class _Filmstrip extends StatefulWidget {
  const _Filmstrip({required this.details, required this.wide});

  final RawImageViewerDetails details;
  final bool wide;

  @override
  State<_Filmstrip> createState() => _FilmstripState();
}

class _FilmstripState extends State<_Filmstrip> {
  final ScrollController _controller = ScrollController();

  double get _height => _thumbHeight(widget.wide);
  double get _width => widget.wide ? 56 : 48;
  static const double _gap = Fluent2Spacing.xs;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _show(now: true));
  }

  @override
  void didUpdateWidget(_Filmstrip oldWidget) {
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
        (widget.details.index * (_width + _gap) +
                _width / 2 +
                Fluent2Spacing.s -
                position.viewportDimension / 2)
            .clamp(position.minScrollExtent, position.maxScrollExtent);
    if (now || !Fluent2Motion.on(context)) {
      position.jumpTo(to);
    } else {
      final motion = context.fluent2Theme.motion;
      position
          .animateTo(to, duration: motion.slow, curve: motion.easyEase)
          .ignore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final details = widget.details;
    final words = RawWidgetsLocalizations.of(context);
    final radius = BorderRadius.circular(t.radiusMedium);
    return Center(
      heightFactor: 1,
      child: SizedBox(
        height: _height + 2 * Fluent2Spacing.s,
        width: details.count * (_width + _gap) - _gap + 2 * Fluent2Spacing.s,
        child: ListView.builder(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.only(
            start: Fluent2Spacing.s,
            end: Fluent2Spacing.s - _gap,
          ),
          itemExtent: _width + _gap,
          itemCount: details.count,
          itemBuilder: (context, i) {
            final chosen = i == details.index;
            return Align(
              alignment: AlignmentDirectional.centerStart,
              child: RawButton(
                onPressed: () => details.goTo(i),
                semanticLabel:
                    details.images[i].semanticLabel ??
                    details.images[i].title ??
                    words.positionLabel(i + 1, details.count),
                semanticSelected: chosen,
                excludeSemantics: true,
                builder: (context, states, _) => SizedBox(
                  width: _width,
                  height: _height,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: radius,
                        // The quiet fill shows where no picture came.
                        child: ColoredBox(
                          color: t.surfaceAlt,
                          child: SizedBox.expand(child: details.thumbnail(i)),
                        ),
                      ),
                      if (states.contains(WidgetState.focused))
                        const IgnorePointer(child: Fluent2FocusRing())
                      else
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: radius,
                            border: Border.all(
                              color: chosen
                                  ? c.compoundBrandStroke
                                  : states.contains(WidgetState.hovered)
                                  ? c.neutralStrokeAccessible
                                  : c.neutralStroke1,
                              width: chosen ? t.strokes.thick : t.strokes.thin,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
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
    final t = context.fluent2Theme;
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: t.spacing.m,
      children: [
        Text(
          words.imageErrorLabel,
          textAlign: TextAlign.center,
          style: t.body1.c(t.colors.neutralForeground3),
        ),
        Fluent2Button(onPressed: retry, child: Text(words.retryButtonLabel)),
      ],
    );
  }
}
