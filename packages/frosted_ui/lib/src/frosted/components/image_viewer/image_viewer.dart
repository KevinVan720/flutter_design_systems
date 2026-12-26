import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../glyphs.dart';
import '../../parts/styled.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../host.dart';
import '../icon-button/round_button.dart';
import '../pressable/pressable.dart';
import '../progress/progress.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

// The night behind a picture, in either theme, and the glass of the buttons
// on it.
const Color _ground = Color(0xFF0C0B13), _glass = Color(0xB83A3846);

// From this width on there is room for buttons beside a picture.
const double _wideFrom = 700;

/// A small picture that opens the image viewer at itself: one of [images], in
/// the box it is given.
///
/// The viewer opens out of it, and closes into the small picture of the image
/// shown last.
///
/// ```dart
/// AspectRatio(aspectRatio: 3 / 2, child: FrostedThumbnail(images: photos, index: 0))
/// ```
class FrostedThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const FrostedThumbnail({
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

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// This part's style, over the theme's `components.media`.
  ///
  /// Reads only `edge`, `borderRadius` and `corners`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final s = FrostedStyleLayers(
      style,
      t.components.media,
      const <WidgetState>{},
      t,
    );
    final corner = FrostedStyleLayers.radiusOf(
      s.cut(FrostedCorners.medium),
      0,
      t.corner(RawCorner.medium, FrostedCorners.r14),
    );
    final radius = BorderRadius.circular(corner);
    final motion = FrostedMotion.of(context);
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: radius,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showFrostedImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      builder: (context, states, picture) => FrostedFocusRing(
        shown: states.contains(WidgetState.focused),
        hovered: states.contains(WidgetState.hovered),
        radius: corner,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: s.edge ?? t.glass.edge,
              width: states.contains(WidgetState.focused)
                  ? FrostedStrokes.regular * 2
                  : FrostedStrokes.regular,
            ),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: ColoredBox(
              color: t.glass.tint,
              child: AnimatedScale(
                scale:
                    states.contains(WidgetState.hovered) &&
                        !states.contains(WidgetState.pressed)
                    ? 1.035
                    : 1,
                duration: motion.slow,
                curve: motion.curve,
                child: child ?? picture,
              ),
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
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows [images] over the whole app, one at a time, from the [initialIndex]th
/// on: turned with a swipe or the arrow keys, zoomed with a pinch, a double tap
/// or the wheel, put away with a pull, Escape, Space or its button. Completes
/// with the index of the image shown last.
///
/// It opens out of the image's [FrostedThumbnail], where one is on the page,
/// and closes into that of the image shown last. [actionsBuilder] adds buttons
/// to its bar (share, delete) for the image shown.
///
/// ```dart
/// await showFrostedImageViewer(context, images: photos, actionsBuilder: (context, index) => [FrostedIconButton(const Icon(FrostedGlyphs.share), semanticLabel: 'Share', onPressed: () => share(photos[index]))]);
/// ```
Future<int?> showFrostedImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final navigator = FrostedHost.navigatorOf(context);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final dark = FrostedTheme.darkOf(context);
  // The viewer stands in the dark, whatever the page is in.
  Widget inDark(Widget child) => themes.wrap(
    FrostedTheme(
      data: dark,
      child: DefaultTextStyle(
        style: dark.textTheme.bodyMedium.c(dark.colorScheme.textPrimary),
        child: IconTheme.merge(
          data: IconThemeData(color: dark.colorScheme.textPrimary),
          child: child,
        ),
      ),
    ),
  );
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      paddingOf: _paddingOf,
      loadingBuilder: (context, progress) =>
          FrostedCircularProgressIndicator(value: progress, size: 36),
      errorBuilder: (context, retry) => _Failed(retry: retry),
      layoutBuilder: (context, details, pictures) => inDark(
        AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: _Layout(
            details: details,
            pictures: pictures,
            actionsBuilder: actionsBuilder,
          ),
        ),
      ),
    ),
  );
}

// The bar's height without the screen's own edge: its words grow with the
// reader's text.
double _barHeight(BuildContext context) {
  final scaler = MediaQuery.textScalerOf(context);
  return 32 + math.max(42, scaler.scale(22) + scaler.scale(16));
}

EdgeInsets _paddingOf(BuildContext context, Size size) {
  final edge = MediaQuery.paddingOf(context);
  final wide = size.width > _wideFrom;
  final side = wide ? 84.0 : 0.0;
  return EdgeInsets.fromLTRB(
    math.max(side, edge.left),
    edge.top + _barHeight(context),
    math.max(side, edge.right),
    edge.bottom + (wide ? 104 : 86),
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
    final t = context.frostedTheme;
    final words = RawWidgetsLocalizations.of(context);
    final motion = FrostedMotion.of(context);
    final edge = MediaQuery.paddingOf(context);
    final wide = MediaQuery.sizeOf(context).width > _wideFrom;
    final image = details.image;
    final place = [
      if (details.count > 1)
        words.positionLabel(details.index + 1, details.count),
      ?image.caption,
    ].join(' · ');
    Widget button(String label, Widget icon, VoidCallback? press) =>
        FrostedIconButton(
          icon,
          semanticLabel: label,
          onPressed: press,
          style: t.components.imageViewer.merge(
            const FrostedStyle(backgroundColor: WidgetStatePropertyAll(_glass)),
          ),
        );
    Widget shown(Widget child) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: AnimatedOpacity(
          opacity: details.showsControls ? 1 : 0,
          duration: motion.base,
          curve: motion.curve,
          child: child,
        ),
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: const ColoredBox(color: _ground),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            _Shade(
              begin: Alignment.topCenter,
              padding: EdgeInsets.fromLTRB(
                18 + edge.left,
                16 + edge.top,
                18 + edge.right,
                16,
              ),
              child: Row(
                spacing: FrostedSpacing.s8,
                children: [
                  Expanded(
                    // The picture says both to a screen reader.
                    child: ExcludeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (image.title case final title?)
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.textTheme.titleMedium.semibold.line(22),
                            ),
                          if (place.isNotEmpty)
                            Text(
                              place,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.textTheme.labelSmall
                                  .line(16)
                                  .c(t.colorScheme.textSecondary),
                            ),
                        ],
                      ),
                    ),
                  ),
                  ...?actionsBuilder?.call(context, details.index),
                  if (details.hasMouse) ...[
                    button(
                      words.zoomOutTooltip,
                      const Icon(FrostedGlyphs.zoomOut),
                      details.zoomOut,
                    ),
                    button(
                      words.zoomInTooltip,
                      const Icon(FrostedGlyphs.zoomIn),
                      details.zoomIn,
                    ),
                  ],
                  button(
                    words.closeButtonLabel,
                    const FrostedGlyph(RawGlyph.close),
                    details.close,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (details.hasMouse && wide && details.count > 1) ...[
          PositionedDirectional(
            start: 18,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                button(
                  words.previousImageTooltip,
                  const FrostedGlyph(RawGlyph.chevronStart),
                  details.previous,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: 18,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                button(
                  words.nextImageTooltip,
                  const FrostedGlyph(RawGlyph.chevronEnd),
                  details.next,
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
              _Shade(
                begin: Alignment.bottomCenter,
                padding: EdgeInsets.only(top: 18, bottom: 18 + edge.bottom),
                child: _Strip(details: details, wide: wide),
              ),
            ),
          ),
      ],
    );
  }
}

// The dark behind the bar and the row of small pictures, so their words read
// on any picture.
class _Shade extends StatelessWidget {
  const _Shade({
    required this.begin,
    required this.padding,
    required this.child,
  });

  final Alignment begin;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: begin,
        end: -begin,
        colors: [_ground.withValues(alpha: .72), _ground.withValues(alpha: 0)],
      ),
    ),
    child: Padding(padding: padding, child: child),
  );
}

// The images in a row, the one shown lifted and kept in view.
class _Strip extends StatefulWidget {
  const _Strip({required this.details, required this.wide});

  final RawImageViewerDetails details;
  final bool wide;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  final ScrollController _controller = ScrollController();

  double get _width => widget.wide ? 62 : 48;
  double get _height => widget.wide ? 42 : 34;
  double get _gap => widget.wide ? 8 : 6;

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
                FrostedSpacing.s16 -
                position.viewportDimension / 2)
            .clamp(position.minScrollExtent, position.maxScrollExtent);
    final motion = FrostedMotion.of(context);
    if (now || !motion.moves) {
      position.jumpTo(to);
    } else {
      position
          .animateTo(to, duration: motion.slow, curve: motion.curve)
          .ignore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final details = widget.details;
    final motion = FrostedMotion.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final row = _width + _gap;
    return SizedBox(
      height: _height + 8,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final all = details.count * row - _gap;
          return ListView.builder(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(
              horizontal: math.max(
                FrostedSpacing.s16,
                (constraints.maxWidth - all) / 2,
              ),
            ),
            itemExtent: row,
            itemCount: details.count,
            itemBuilder: (context, i) {
              final chosen = i == details.index;
              return Align(
                alignment: AlignmentDirectional.bottomStart,
                child: RawButton(
                  onPressed: () => details.goTo(i),
                  semanticLabel:
                      details.images[i].semanticLabel ??
                      details.images[i].title ??
                      words.positionLabel(i + 1, details.count),
                  semanticSelected: chosen,
                  excludeSemantics: true,
                  builder: (context, states, _) => AnimatedSlide(
                    offset: Offset(0, chosen ? -4 / _height : 0),
                    duration: motion.base,
                    curve: motion.curve,
                    child: AnimatedOpacity(
                      opacity: chosen || states.contains(WidgetState.focused)
                          ? 1
                          : states.contains(WidgetState.hovered)
                          ? .85
                          : .55,
                      duration: motion.base,
                      child: Container(
                        width: _width,
                        height: _height,
                        foregroundDecoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            FrostedCorners.r9,
                          ),
                          border: chosen || states.contains(WidgetState.focused)
                              ? Border.all(
                                  color: const Color(0xFFFFFFFF),
                                  width: 2,
                                )
                              : null,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            FrostedCorners.r9,
                          ),
                          child: details.thumbnail(i),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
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
    final dark = FrostedTheme.darkOf(context);
    final words = RawWidgetsLocalizations.of(context);
    return FrostedTheme(
      data: dark,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: FrostedSpacing.s12,
        children: [
          Text(
            words.imageErrorLabel,
            textAlign: TextAlign.center,
            style: dark.textTheme.bodyMedium.c(dark.colorScheme.textPrimary),
          ),
          FrostedButton.glass(
            size: FrostedButtonSize.small,
            onPressed: retry,
            child: Text(words.retryButtonLabel),
          ),
        ],
      ),
    );
  }
}
