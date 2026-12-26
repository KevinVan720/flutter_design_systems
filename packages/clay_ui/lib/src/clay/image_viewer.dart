/// Images over the whole screen, one at a time, between slabs of clay.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'feedback.dart' show ClayProgressRing, ClaySpinner;
import 'fonts.dart';
import 'shared/corners.dart';
import 'shared/glyph_slot.dart';
import 'shared/menu.dart';
import 'shared/spring.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

// From this width on there is room for balls beside a picture.
const double _wideFrom = 700;

// The slabs' distance from the screen's edges and from the picture, and the room
// in the lower one.
const double _off = ClaySpacing.medium, _pad = ClaySpacing.small;

/// A small picture that opens the image viewer at itself: one of [images], on a
/// piece of clay as large as the box it is given.
///
/// It comes up under the pointer and the keyboard, and sinks under a press. The
/// viewer opens out of it, and closes into the small picture of the image shown
/// last.
///
/// ```dart
/// const AspectRatio(aspectRatio: 3 / 2, child: ClayThumbnail(images: [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')], index: 0))
/// ```
class ClayThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const ClayThumbnail({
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

  /// This picture's own style, over [ClayThemeData.mediaStyle]: `fill` the clay
  /// round it.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.mediaStyle], const {});
    final face = clayStyledDecoration(
      ClaySurfaceDecoration.raised(
        c,
        color: layered.backgroundColor,
        radius: clayCornerRadius(theme, layered, RawCorner.medium),
      ),
      theme,
      layered,
      RawCorner.medium,
    );
    final rim =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.all(ClaySpacing.tight);
    final inner = clayNestedIn(ClaySurfaceDecoration.well(c), face, rim);
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: BorderRadius.circular(face.radius),
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () =>
              showClayImageViewer(context, images: images, initialIndex: index),
      builder: (context, states, picture) => AnimatedClaySurface(
        decoration: face.copyWith(
          press: states.contains(WidgetState.pressed) ? 1 : 0,
          lift: states.contains(WidgetState.hovered) ? 1 : 0,
          focus: states.contains(WidgetState.focused) ? 1 : 0,
          focusColor: c.focus,
        ),
        child: Padding(
          padding: rim,
          child: ClayCornerClip(
            radius: inner.radius,
            shape: inner.shape,
            child: SizedBox.expand(
              child: ColoredBox(color: c.well, child: child ?? picture),
            ),
          ),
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
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}

/// Shows [images] over the whole app, one at a time, from the [initialIndex]th
/// on: turned with a swipe or the arrow keys, zoomed with a pinch, a double tap
/// or the wheel, put away with a pull, Escape, Space or its button. Completes
/// with the index of the image shown last.
///
/// The images stand on the page's background, between a slab with their words
/// and the buttons and one with all of them small. It opens out of the image's
/// [ClayThumbnail], where one is on the page, and closes into that of the image
/// shown last. [actionsBuilder] adds buttons to the slab (share, delete) for the
/// image shown.
///
/// ```dart
/// showClayImageViewer(context, images: photos, actionsBuilder: (context, index) => [ClayIconButton.plain(onPressed: () {}, icon: const Icon(LucideIcons.share), tooltip: 'Share')])
/// ```
Future<int?> showClayImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final theme = ClayTheme.of(context);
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
      loadingBuilder: (context, progress) => dressed(
        progress == null
            ? const ClaySpinner(size: 40)
            : ClayProgressRing(value: progress, size: 48, thickness: 8),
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

// The upper slab's height: its words grow with the reader's text.
double _barHeight(BuildContext context, ClayThemeData theme) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) =>
      scaler.scale(style.fontSize ?? 15) * (style.height ?? 1.4);
  return math.max(
    theme.controlHeight + ClaySpacing.small,
    line(theme.textTheme.label) +
        line(theme.textTheme.caption) +
        ClaySpacing.regular,
  );
}

double _thumbHeight(bool wide) => wide ? 44 : 36;

EdgeInsets _paddingOf(BuildContext context, Size size, ClayThemeData theme) {
  final edge = MediaQuery.paddingOf(context);
  final wide = size.width > _wideFrom;
  final side = wide ? 84.0 : 0.0;
  return EdgeInsets.fromLTRB(
    math.max(side, edge.left),
    edge.top + _barHeight(context, theme) + 2 * _off,
    math.max(side, edge.right),
    edge.bottom + _thumbHeight(wide) + 2 * _pad + 2 * _off,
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
    final theme = ClayTheme.of(context);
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
    final own = clayMenuDecoration(theme);
    final fill = layered.backgroundColor;
    final slab = clayStyledDecoration(
      fill == null ? own : own.tinted(c, fill),
      theme,
      layered,
      RawCorner.large,
    );
    final ink = layered.foregroundColor ?? c.text;
    final still = RawMotionPolicy.of(context).reduceMotion;
    // The slabs come up as the viewer opens and sink away when they are not
    // wanted.
    Widget shown(Widget child, {required double from}) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: ClaySpring(
          target: details.showsControls ? 1 : 0,
          damping: theme.motion.panelSpring.dampingRatio,
          stiffness: theme.motion.panelSpring.stiffness,
          builder: (context, t) => Opacity(
            opacity: t.clamp(0, 1),
            child: Transform.translate(
              offset: still ? Offset.zero : Offset(0, from * (1 - t)),
              child: child,
            ),
          ),
        ),
      ),
    );
    Widget ball(String label, RawGlyph glyph, VoidCallback? press) =>
        ClayIconButton(
          onPressed: press,
          icon: clayGlyph(context, glyph),
          tooltip: label,
        );
    Widget plain(String label, RawGlyph glyph, VoidCallback? press) =>
        ClayIconButton.plain(
          onPressed: press,
          icon: clayGlyph(context, glyph),
          tooltip: label,
        );
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: ColoredBox(color: c.background),
        ),
        pictures,
        Positioned(
          left: _off + edge.left,
          right: _off + edge.right,
          top: _off + edge.top,
          child: shown(
            from: -ClaySpacing.regular,
            ClaySurface(
              decoration: slab,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: _barHeight(context, theme),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: ClaySpacing.roomy,
                    end: ClaySpacing.small,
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
                                  style: theme.textTheme.label
                                      .copyWith(
                                        color: ink,
                                        fontWeight: FontWeight.w600,
                                        fontVariations: clayWeight(
                                          FontWeight.w600,
                                        ),
                                      )
                                      .merge(layered.textStyle),
                                ),
                              if (place.isNotEmpty)
                                Text(
                                  place,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.caption,
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: ClaySpacing.small),
                      ...?actionsBuilder?.call(context, details.index),
                      if (details.hasMouse) ...[
                        plain(
                          words.zoomOutTooltip,
                          RawGlyph.remove,
                          details.zoomOut,
                        ),
                        plain(
                          words.zoomInTooltip,
                          RawGlyph.add,
                          details.zoomIn,
                        ),
                      ],
                      plain(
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
            start: ClaySpacing.roomy,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                from: 0,
                ball(
                  words.previousImageTooltip,
                  RawGlyph.chevronStart,
                  details.previous,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: ClaySpacing.roomy,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                from: 0,
                ball(words.nextImageTooltip, RawGlyph.chevronEnd, details.next),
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
                from: ClaySpacing.regular,
                _Strip(details: details, slab: slab, wide: wide),
              ),
            ),
          ),
      ],
    );
  }
}

// The images on a slab of their own, lying in it; the one shown has come up in
// the accent's clay, and is kept in view.
class _Strip extends StatefulWidget {
  const _Strip({required this.details, required this.slab, required this.wide});

  final RawImageViewerDetails details;
  final ClaySurfaceDecoration slab;
  final bool wide;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  final ScrollController _controller = ScrollController();

  double get _height => _thumbHeight(widget.wide);
  double get _width => widget.wide ? 62 : 50;
  static const double _gap = 6;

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
        (widget.details.index * (_width + _gap) +
                _width / 2 +
                _pad -
                position.viewportDimension / 2)
            .clamp(position.minScrollExtent, position.maxScrollExtent);
    if (now || RawMotionPolicy.of(context).reduceMotion) {
      position.jumpTo(to);
    } else {
      position
          .animateTo(
            to,
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
          )
          .ignore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final details = widget.details;
    final words = RawWidgetsLocalizations.of(context);
    final slab = widget.slab;
    final piece = clayNestedIn(
      ClaySurfaceDecoration.raised(c),
      slab,
      const EdgeInsets.all(_pad),
    );
    final radius = math.max(piece.radius, 8.0);
    return ClaySurface(
      decoration: slab,
      child: ClayCornerClip(
        radius: slab.radius,
        shape: slab.shape,
        child: SizedBox(
          height: _height + 2 * _pad,
          width: details.count * (_width + _gap) - _gap + 2 * _pad,
          child: ListView.builder(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsetsDirectional.only(
              start: _pad,
              end: _pad - _gap,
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
                  builder: (context, states, _) => ClaySpring(
                    target: chosen ? 1 : 0,
                    builder: (context, up) {
                      final pressed = states.contains(WidgetState.pressed);
                      return SizedBox(
                        width: _width,
                        height: _height,
                        child: Transform.scale(
                          scale: 0.86 + 0.14 * up,
                          child: AnimatedClaySurface(
                            decoration:
                                ClaySurfaceDecoration.raised(
                                  c,
                                  color: chosen ? c.accent : null,
                                  radius: radius,
                                ).copyWith(
                                  elevation: chosen ? 1 : 0.5,
                                  press: pressed ? 1 : 0,
                                  lift: states.contains(WidgetState.hovered)
                                      ? 1
                                      : 0,
                                  focus: states.contains(WidgetState.focused)
                                      ? 1
                                      : 0,
                                  focusColor: c.focus,
                                ),
                            child: Padding(
                              padding: const EdgeInsets.all(3),
                              child: ClayCornerClip(
                                radius: radius - 3,
                                // The well shows where no picture came.
                                child: ColoredBox(
                                  color: c.well,
                                  child: SizedBox.expand(
                                    child: details.thumbnail(i),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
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
          style: ClayTheme.of(context).textTheme.body,
        ),
        const SizedBox(height: ClaySpacing.medium),
        ClayButton(onPressed: retry, child: Text(words.retryButtonLabel)),
      ],
    );
  }
}
