import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'overlays.dart' show StreamlineTooltip;
import 'status.dart' show StreamlineSpinner;

export 'package:ui_core/ui_core.dart' show RawViewerImage;

// From this width on there is room for keys beside a picture.
const double _wideFrom = 700;

// What the lamps under the small pictures take, with the air under them.
const double _lampRoom = 14;

/// A small picture that opens the image viewer at itself: one of [images],
/// behind glass in a chrome rim, as large as the box it is given.
///
/// The viewer opens out of it, and closes into the small picture of the image
/// shown last.
///
/// ```dart
/// const AspectRatio(
///   aspectRatio: 3 / 2,
///   child: StreamlineThumbnail(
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
/// {@category Display}
class StreamlineThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const StreamlineThumbnail({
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

  /// Its style over [StreamlineThemeData.mediaStyle]: `borderRadius`, and its
  /// own light ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  static const double _rim = 3.4, _corner = 14;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final radius =
        radiusOf(
          RawStyleOf([style, theme.mediaStyle], const {}),
          Directionality.of(context),
        ) ??
        Metal.of(context).corner(_corner);
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: BorderRadius.circular(
        math.max(0, radius - Metal.of(context).rim(_rim)),
      ),
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showStreamlineImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      builder: (context, states, picture) => dressed(
        context,
        [style, theme.mediaStyle],
        (context) => _Picture(
          radius: radius,
          rim: _rim,
          states: states,
          child: child ?? picture,
        ),
        ground: DressedGround.plate,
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
        DiagnosticsProperty<StreamlineStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('child', child, defaultValue: null))
      ..add(ObjectFlagProperty.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

// A picture behind glass in a chrome rim. A press pushes it in, a mouse brings
// the lamp's reflection in its glass, the keyboard's lamp lights the rim.
class _Picture extends StatelessWidget {
  const _Picture({
    required this.radius,
    required this.rim,
    required this.states,
    required this.child,
  });

  final double radius, rim;
  final Set<WidgetState> states;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    RRect outline(Size s) => rr(Offset.zero & s, radius);
    final inset = m.rim(rim);
    return Stack(
      fit: StackFit.expand,
      children: [
        MetalPart(
          states: states,
          reactive: false,
          paint: (c, s, v) => c.rrect(
            m.frame(c, outline(s), rim, false, shadow: 0.6, focus: v.focus),
            Ink(m.colors.dial),
          ),
          child: Padding(
            padding: EdgeInsets.all(inset),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(math.max(0, radius - inset)),
              child: child,
            ),
          ),
        ),
        MetalPart(
          states: {...states}..remove(WidgetState.focused),
          paint: (c, s, v) {
            final face = outline(s).deflate(inset);
            innerShadowAll(
              c,
              face,
              1.8 + 3 * v.press,
              Color.fromRGBO(0, 0, 0, 0.3 + 0.3 * v.press),
              dy: 1 + 1.6 * v.press,
            );
            m.streak(c, face, v, glass: true, within: face);
          },
        ),
      ],
    );
  }
}

/// Shows [images] over the whole app, one at a time, from the [initialIndex]th
/// on: turned with a swipe or the arrow keys, zoomed with a pinch, a double tap
/// or the wheel, put away with a pull, Escape, Space or its key. Completes with
/// the index of the image shown last.
///
/// The images stand under an enamel bar with their title and the keys, and over
/// a row with all of them small. It opens out of the image's
/// [StreamlineThumbnail], where one is on the page, and closes into that of the
/// image shown last. [actionsBuilder] adds keys at the top (share, delete) for
/// the image shown.
///
/// ```dart
/// showStreamlineImageViewer(
///   context,
///   images: photos,
///   actionsBuilder: (context, index) => [
///     StreamlineIconButton(
///       flat: true,
///       onPressed: () {},
///       icon: const StreamlineIcon(StreamlineIcons.upload),
///       semanticLabel: 'Share',
///     ),
///   ],
/// )
/// ```
///
/// {@category Display}
Future<int?> showStreamlineImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(
    from: streamlineThemesFrom(context),
    to: navigator.context,
  );
  Widget own(WidgetBuilder build) => themes.wrap(
    Builder(
      builder: (context) => DefaultTextStyle(
        style: StreamlineTheme.of(context).textTheme.body,
        // Over the app, not on the card it was opened from.
        child: StreamlineSeat(seated: false, child: Builder(builder: build)),
      ),
    ),
  );
  final theme = StreamlineTheme.of(context);
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      paddingOf: (context, size) => _paddingOf(context, size, theme),
      loadingBuilder: (context, progress) =>
          own((context) => const StreamlineSpinner(size: 44)),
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
double _barHeight(BuildContext context, StreamlineThemeData theme) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) =>
      scaler.scale(style.fontSize ?? 15) * (style.height ?? 1.4);
  return math.max(
    62,
    line(theme.textTheme.heading) + line(theme.textTheme.small) + 18,
  );
}

Size _small(bool wide) => wide ? const Size(66, 48) : const Size(54, 40);

EdgeInsets _paddingOf(
  BuildContext context,
  Size size,
  StreamlineThemeData theme,
) {
  final edge = MediaQuery.paddingOf(context);
  final wide = size.width > _wideFrom;
  final side = wide ? 88.0 : 0.0;
  return EdgeInsets.fromLTRB(
    math.max(side, edge.left),
    edge.top + _barHeight(context, theme) + 16,
    math.max(side, edge.right),
    edge.bottom + _small(wide).height + 50,
  );
}

// The bar over the pictures: enamel with a chrome rod along its foot.
class _BarPainter extends CustomPainter {
  _BarPainter(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    c.rect(r, vgrad(r, [lighten(m.enamel, m.night ? 0.05 : 0.35), m.enamel]));
    m.rod(c, Rect.fromLTWH(0, s.height - 5, s.width, 5));
  }

  @override
  bool shouldRepaint(_BarPainter old) => old.m != m;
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
    final m = Metal.of(context);
    final theme = m.theme;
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
          duration: const Duration(milliseconds: 220),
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
    Widget key(
      String label,
      RawGlyph glyph,
      VoidCallback? press, {
      bool flat = true,
    }) => StreamlineTooltip(
      message: label,
      child: StreamlineIconButton(
        flat: flat,
        style: theme.imageViewerStyle,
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
          child: ColoredBox(color: c.page),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            from: -12,
            StreamlinePaint(
              painter: _BarPainter(m),
              child: Padding(
                padding: EdgeInsets.only(
                  left: edge.left,
                  right: edge.right,
                  top: edge.top,
                  bottom: 5,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: _barHeight(context, theme) - 5,
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 18,
                      end: 8,
                    ),
                    child: StreamlineSeat(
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
                                      style: theme.textTheme.small.copyWith(
                                        color: c.inkSoft,
                                      ),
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
        ),
        if (details.hasMouse && wide && details.count > 1) ...[
          PositionedDirectional(
            start: 20,
            top: 0,
            bottom: 0,
            width: 48,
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
            width: 48,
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
                color: c.page,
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

// The lamp under a small picture: lit under the one shown, dark glass under the
// others.
class _Lamp extends StatelessWidget {
  const _Lamp({required this.lit});

  final bool lit;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return MetalPart(
      states: const {},
      reactive: false,
      on: lit ? 1 : 0,
      onDuration: const Duration(milliseconds: 180),
      offDuration: const Duration(milliseconds: 260),
      onCurve: Curves.easeOutCubic,
      paint: (c, s, v) => m.jewel(
        c,
        s.center(Offset.zero),
        2.8,
        v.on.clamp(0.0, 1.0),
        glow: 0.7,
      ),
    );
  }
}

// The images small, in a row, a jewel lamp lit under the one shown, which is kept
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
      height: _size.height + _pad + _lampRoom,
      width: details.count * (_size.width + _gap) - _gap + 2 * _pad,
      child: ListView.builder(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.only(
          start: _pad,
          end: _pad - _gap,
          top: 10,
        ),
        itemExtent: _size.width + _gap,
        itemCount: details.count,
        itemBuilder: (context, i) {
          final chosen = i == details.index;
          return Align(
            alignment: AlignmentDirectional.topStart,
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
                builder: (context, states, _) => Stack(
                  fit: StackFit.expand,
                  clipBehavior: Clip.none,
                  children: [
                    _Picture(
                      radius: 9,
                      rim: 2.4,
                      states: states,
                      child: details.thumbnail(i),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: -17,
                      height: 14,
                      child: _Lamp(lit: chosen),
                    ),
                  ],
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
        StreamlineButton(onPressed: retry, child: Text(words.retryButtonLabel)),
      ],
    );
  }
}
