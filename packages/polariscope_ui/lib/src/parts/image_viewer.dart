import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/moulding.dart';
import '../material/surface.dart';
import '../theme/bands.dart';
import '../theme/effects.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'feedback.dart' show PolariscopeSpinner;
import 'overlays.dart' show PolariscopeTooltip;

export 'package:ui_core/ui_core.dart' show RawViewerImage;

// From this width on there is room for keys beside a picture.
const double _wideFrom = 700;

/// A small picture that opens the image viewer at itself: one of [images], set in
/// a plate as large as the box it is given.
///
/// The viewer opens out of it, and closes into the small picture of the image
/// shown last.
///
/// ```dart
/// const AspectRatio(aspectRatio: 3 / 2, child: PolariscopeThumbnail(images: [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')], index: 0))
/// ```
///
/// {@category Display}
class PolariscopeThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const PolariscopeThumbnail({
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

  /// Its style over [PolariscopeThemeData.mediaStyle]: `backgroundColor` (its
  /// plate), `borderRadius`, and its own light ([PolariscopeBands.asStyle],
  /// [PolariscopeEffects.asStyle]).
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).mediaStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final radius = radiusOf(
      RawStyleOf([style, theme.mediaStyle], const {}),
      theme.shapes.control,
      Directionality.of(context),
    );
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: BorderRadius.circular(radius),
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showPolariscopeImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      builder: (context, states, picture) => _Picture(
        kind: PolariscopeThumbnail,
        radius: radius,
        rim: 5,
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
        DiagnosticsProperty<PolariscopeStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// A picture set in a plate: the pointer loads the plastic round it, the
// keyboard's tint and, for the one shown, the key's ink lie on that rim.
class _Picture extends StatelessWidget {
  const _Picture({
    this.kind,
    required this.radius,
    required this.rim,
    required this.states,
    this.chosen = false,
    required this.child,
  });

  final Object? kind;
  final double radius;
  final double rim;
  final Set<WidgetState> states;
  final bool chosen;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    return Moulding(
      kind: kind,
      mould: Mould(
        ground: c.plate,
        radius: radius,
        print: chosen ? MouldPrint(color: c.key) : null,
      ),
      pressed: pressedIn(states),
      focused: focusedIn(states),
      child: Padding(
        padding: EdgeInsets.all(rim),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(concentric(radius, rim)),
          child: SizedBox.expand(child: child),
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
/// The images stand on the bench under their title, with the keys beside it, and
/// over a row with all of them small. It opens out of the image's
/// [PolariscopeThumbnail], where one is on the page, and closes into that of the
/// image shown last. [actionsBuilder] adds keys at the top (share, delete) for
/// the image shown.
///
/// ```dart
/// showPolariscopeImageViewer(context, images: photos, actionsBuilder: (context, index) => [PolariscopeIconButton(flat: true, onPressed: () {}, icon: const PolariscopeIcon(PolariscopeIcons.upload), semanticLabel: 'Share')])
/// ```
///
/// {@category Display}
Future<int?> showPolariscopeImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(
    from: polariscopeThemesFrom(context),
    to: navigator.context,
  );
  final layers = [PolariscopeTheme.of(context).imageViewerStyle];
  Widget own(WidgetBuilder build) => themes.wrap(
    Builder(
      builder: (context) => dressed(
        context,
        layers,
        (context) => DefaultTextStyle(
          style: PolariscopeTheme.of(context).textTheme.body,
          child: build(context),
        ),
        ground: DressedGround.window,
      ),
    ),
  );
  final theme = PolariscopeTheme.of(context);
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      paddingOf: (context, size) => _paddingOf(context, size, theme),
      loadingBuilder: (context, progress) =>
          own((context) => const PolariscopeSpinner(size: 40)),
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
double _barHeight(BuildContext context, PolariscopeThemeData theme) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) =>
      scaler.scale(style.fontSize ?? 15) * (style.height ?? 1.4);
  return math.max(
    60,
    line(theme.textTheme.heading) + line(theme.textTheme.small) + 16,
  );
}

Size _small(bool wide) => wide ? const Size(66, 48) : const Size(54, 40);

EdgeInsets _paddingOf(
  BuildContext context,
  Size size,
  PolariscopeThemeData theme,
) {
  final edge = MediaQuery.paddingOf(context);
  final wide = size.width > _wideFrom;
  final side = wide ? 84.0 : 0.0;
  return EdgeInsets.fromLTRB(
    math.max(side, edge.left),
    edge.top + _barHeight(context, theme) + 16,
    math.max(side, edge.right),
    edge.bottom + _small(wide).height + 48,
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
    final theme = PolariscopeTheme.of(context);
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
          duration: still ? Duration.zero : theme.motion.release,
          curve: Curves.easeOutCubic,
          builder: (context, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, from * (1 - t)),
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
    }) => PolariscopeTooltip(
      message: label,
      child: PolariscopeIconButton(
        flat: flat,
        onPressed: press,
        icon: theme.glyphs.build(context, glyph),
        semanticLabel: label,
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: ColoredBox(color: c.stage),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            from: -12,
            // Zoomed in, a picture goes under the bar.
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.stage,
                border: Border(bottom: BorderSide(color: c.rule)),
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
                                    style: theme.textTheme.heading,
                                  ),
                                if (place.isNotEmpty)
                                  Text(
                                    place,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.small,
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const Gap(8),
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
            start: 20,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                key(
                  words.previousImageTooltip,
                  RawGlyph.chevronStart,
                  details.previous,
                  flat: false,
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
                key(
                  words.nextImageTooltip,
                  RawGlyph.chevronEnd,
                  details.next,
                  flat: false,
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
                color: c.stage,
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

// The images small, in a row; the plate of the one shown is printed in the key's
// ink, and it is kept in view.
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
  static const double _gap = 8, _pad = 16;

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
                builder: (context, states, _) => _Picture(
                  radius: cornerOf(PolariscopeTheme.of(context), 10),
                  rim: 3,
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
        const Gap(12),
        PolariscopeButton(
          onPressed: retry,
          child: Text(words.retryButtonLabel),
        ),
      ],
    );
  }
}
