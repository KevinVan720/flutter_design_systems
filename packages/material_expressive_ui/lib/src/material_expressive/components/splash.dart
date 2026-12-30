/// The page an app shows while it starts.
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../parts/shape/graphics/graphics.dart';
import '../parts/shape/library.dart';
import '../internal/tokens/fab_large_tokens.g.dart';
import '../internal/tokens/loading_indicator_tokens.g.dart';
import '../motion.dart';
import '../shape.dart';
import '../spacing.dart';
import '../strings.dart';
import '../theme.dart';
import 'loading.dart';
import '../parts/part_style.dart';
import '../component_themes.dart';
import '../parts/child_widgets.dart';

/// The background of an [ExpressiveSplashScreen].
enum ExpressiveSplashScreenBackground {
  /// That of a page.
  surface,

  /// The theme's main colour.
  primary,
}

/// Builds a mark of your own. While [restoring] is true, the app is still
/// starting.
typedef ExpressiveSplashScreenMarkBuilder = Widget Function(
  BuildContext context,
  bool restoring,
);

/// How many frames it waits for the first page.
const int _anchorFrames = 4;

/// The size of the box for a mark.
const double _markBox = ExpressiveFabLargeTokens.containerHeight;

/// The size of the shape in that box.
const double _markShape =
    _markBox *
    ExpressiveLoadingIndicatorTokens.activeSize /
    ExpressiveLoadingIndicatorTokens.containerHeight;

/// The mark in the middle of an [ExpressiveSplashScreen], with an optional
/// [wordmark] below it.
///
/// ```dart
/// ExpressiveSplashScreenMark(wordmark: Text('Steady'), background: ExpressiveSplashScreenBackground.primary)
/// ```
class ExpressiveSplashScreenMark extends StatelessWidget {
  /// A mark with one of Material's shapes, which moves while the app starts.
  const ExpressiveSplashScreenMark({
    this.shape = ExpressiveMaterialShape.cookie9Sided,
    this.wordmark,
    this.background = ExpressiveSplashScreenBackground.surface,
    this.restoring = false,
    this.style,
    super.key,
  }) : builder = null;

  /// A mark of your own.
  ///
  /// Put an [ExpressiveSplashScreenSource] around the piece that turns into the
  /// first page.
  const ExpressiveSplashScreenMark.custom({
    required ExpressiveSplashScreenMarkBuilder this.builder,
    this.wordmark,
    this.background = ExpressiveSplashScreenBackground.surface,
    this.restoring = false,
    this.style,
    super.key,
  }) : shape = null;

  /// The shape; null for a mark of your own.
  final ExpressiveMaterialShape? shape;

  /// Builds a mark of your own; null for a shape.
  final ExpressiveSplashScreenMarkBuilder? builder;

  /// The app's name below the mark.
  final Widget? wordmark;

  /// The background.
  final ExpressiveSplashScreenBackground background;

  /// Whether the app is still starting. An [ExpressiveSplashScreen] sets it by
  /// itself.
  final bool restoring;

  /// Its style. The theme has none for it.
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  /// `textStyle` is for the [wordmark].
  final ExpressiveComponentThemeData? style;

  /// The colour of the background in the [theme].
  Color backgroundColor(ExpressiveThemeData theme) => switch (background) {
    ExpressiveSplashScreenBackground.surface => theme.colors.surface,
    ExpressiveSplashScreenBackground.primary => theme.colors.primary,
  };

  /// The colour of the mark in the [theme].
  Color markColor(ExpressiveThemeData theme) => switch (background) {
    ExpressiveSplashScreenBackground.surface => theme.colors.primary,
    ExpressiveSplashScreenBackground.primary => theme.colors.onPrimary,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final own = ExpressivePartStyle(
      const ExpressiveComponentThemeData(),
      style,
    );
    final frame = _SplashFrame.maybeOf(context);
    final running = frame?.restoring ?? restoring;
    final ink = own.foreground ?? markColor(t);
    final shape = this.shape;
    final mark = shape == null
        ? builder!(context, running)
        : ExpressiveSplashScreenSource(
            shape: shape,
            color: ink,
            child: _ShapeMark(shape: shape, color: ink, running: running),
          );
    final onBackground = switch (background) {
      ExpressiveSplashScreenBackground.surface => t.colors.onSurface,
      ExpressiveSplashScreenBackground.primary => t.colors.onPrimary,
    };
    Widget content = Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          mark,
          if (wordmark != null) ...<Widget>[
            const SizedBox(height: ExpressiveSpacing.s24),
            expressiveTextChild(
              wordmark!,
              textAlign: TextAlign.center,
              style: t.type.headlineMedium
                  .merge(own.textStyle)
                  .copyWith(color: own.textStyle?.color ?? onBackground),
            ),
          ],
        ],
      ),
    );
    if (frame == null) {
      content = ColoredBox(
        color: own.background ?? backgroundColor(t),
        child: content,
      );
    }
    return content;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<ExpressiveMaterialShape>(
          'shape',
          shape,
          defaultValue: ExpressiveMaterialShape.cookie9Sided,
        ),
      )
      ..add(
        ObjectFlagProperty<ExpressiveSplashScreenMarkBuilder?>.has(
          'builder',
          builder,
        ),
      )
      ..add(
        DiagnosticsProperty<Widget>('wordmark', wordmark, defaultValue: null),
      )
      ..add(
        EnumProperty<ExpressiveSplashScreenBackground>(
          'background',
          background,
          defaultValue: ExpressiveSplashScreenBackground.surface,
        ),
      )
      ..add(FlagProperty('restoring', value: restoring, ifTrue: 'restoring'))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A mark with one of Material's shapes.
class _ShapeMark extends StatelessWidget {
  const _ShapeMark({
    required this.shape,
    required this.color,
    required this.running,
  });

  final ExpressiveMaterialShape shape;
  final Color color;
  final bool running;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: _markShape,
    child: OverflowBox(
      maxWidth: _markBox,
      maxHeight: _markBox,
      child: SizedBox.square(
        dimension: _markBox,
        child: running
            ? FittedBox(child: ExpressiveLoadingIndicator(color: color))
            : Center(
                child: SizedBox.square(
                  dimension: _markShape,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: color,
                      shape: ExpressiveMaterialShapeBorder(shape),
                    ),
                  ),
                ),
              ),
      ),
    ),
  );
}

/// The piece of a mark that turns into an [ExpressiveSplashScreenAnchor] of the
/// first page. The rest fades out.
///
/// ```dart
/// ExpressiveSplashScreenSource(corner: ExpressiveCorner.extraLarge, color: t.colors.primaryContainer, child: bigBlock)
/// ```
class ExpressiveSplashScreenSource extends StatefulWidget {
  /// Marks [child] as this piece.
  const ExpressiveSplashScreenSource({
    required this.child,
    this.shape,
    this.corner = ExpressiveCorner.extraLarge,
    this.color,
    super.key,
  });

  /// The piece.
  final Widget child;

  /// One of Material's shapes; when null, a rectangle with [corner].
  final ExpressiveMaterialShape? shape;

  /// The corners when there is no [shape].
  final ExpressiveCorner corner;

  /// The colour; when null, the theme's main colour.
  final Color? color;

  @override
  State<ExpressiveSplashScreenSource> createState() => _SplashSourceState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<ExpressiveMaterialShape>(
          'shape',
          shape,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveCorner>(
          'corner',
          corner,
          defaultValue: ExpressiveCorner.extraLarge,
        ),
      )
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

class _SplashSourceState extends State<ExpressiveSplashScreenSource> {
  _ExpressiveSplashScreenState? _host;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final host = _SplashScope.maybeOf(context);
    if (host != _host) {
      _host?._sources.remove(this);
      _host = host;
      host?._sources.add(this);
    }
  }

  @override
  void dispose() {
    _host?._sources.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The morph draws the piece while it hands off.
    final handingOff = _SplashScope.handingOff(context, this);
    return Opacity(opacity: handingOff ? 0 : 1, child: widget.child);
  }
}

/// The widget of the first page into which the mark turns, such as a button or
/// a search bar.
///
/// Without an [ExpressiveSplashScreen] it does nothing.
///
/// ```dart
/// ExpressiveSplashScreenAnchor(corner: ExpressiveCorner.full, color: t.colors.primary, child: ExpressiveFilledButton(onPressed: measure, child: const Text('Measure now')))
/// ```
class ExpressiveSplashScreenAnchor extends StatefulWidget {
  /// Marks [child] as this widget.
  const ExpressiveSplashScreenAnchor({
    required this.child,
    this.shape,
    this.corner = ExpressiveCorner.full,
    this.color,
    super.key,
  });

  /// The widget.
  final Widget child;

  /// One of Material's shapes; when null, a rectangle with [corner].
  final ExpressiveMaterialShape? shape;

  /// The corners when there is no [shape].
  final ExpressiveCorner corner;

  /// The background of [child]; when null, the colour of the mark.
  final Color? color;

  @override
  State<ExpressiveSplashScreenAnchor> createState() => _SplashAnchorState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<ExpressiveMaterialShape>(
          'shape',
          shape,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveCorner>(
          'corner',
          corner,
          defaultValue: ExpressiveCorner.full,
        ),
      )
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

class _SplashAnchorState extends State<ExpressiveSplashScreenAnchor> {
  _ExpressiveSplashScreenState? _host;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final host = _SplashScope.maybeOf(context);
    if (host != _host) {
      _host?._anchors.remove(this);
      _host = host;
      host?._anchors.add(this);
    }
  }

  @override
  void dispose() {
    _host?._anchors.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final host = _SplashScope.maybeOf(context);
    final landing = host != null && _SplashScope.landsOn(context, this);
    // One structure always, so the child's state survives the handoff.
    return AnimatedBuilder(
      animation: landing ? host._reveal : kAlwaysCompleteAnimation,
      builder: (context, child) => Opacity(
        opacity: landing ? host._reveal.value.clamp(0.0, 1.0) : 1,
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// Shows a [mark] over the app while it starts, which then turns into a widget
/// of the first page.
///
/// Put it in the `builder` of the app, inside the [ExpressiveHost], and set
/// [restoring] to false when the app is ready. Mark the widget of the first
/// page with an [ExpressiveSplashScreenAnchor]; without one, the mark fades
/// out.
///
/// ```dart
/// ExpressiveSplashScreen(restoring: session.isRestoring, restoringLabel: 'Restoring your session', mark: const ExpressiveSplashScreenMark(wordmark: Text('Steady')), child: child!)
/// ```
class ExpressiveSplashScreen extends StatefulWidget {
  /// Shows [mark] over [child] while [restoring].
  const ExpressiveSplashScreen({
    required this.restoring,
    required this.mark,
    required this.child,
    this.restoringLabel,
    super.key,
  });

  /// Whether the app is still starting.
  final bool restoring;

  /// The mark and its background.
  final ExpressiveSplashScreenMark mark;

  /// The app.
  final Widget child;

  /// What a screen reader reads while the app starts; "Loading" in the app's
  /// language when null.
  final String? restoringLabel;

  /// The key of what covers the app.
  static const Key overlayKey = ValueKey<String>('expressive-splash');

  @override
  State<ExpressiveSplashScreen> createState() => _ExpressiveSplashScreenState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('restoring', restoring))
      ..add(DiagnosticsProperty<ExpressiveSplashScreenMark>('mark', mark))
      ..add(
        StringProperty('restoringLabel', restoringLabel, defaultValue: null),
      );
  }
}

enum _Phase { mark, handoff, fade, done }

/// The change from the mark to the widget of the first page.
class _Handoff {
  _Handoff({
    required this.morph,
    required this.from,
    required this.target,
    required this.fromColor,
    required this.toColor,
  });

  final ExpressivePolygonMorph morph;
  final Offset from;
  final Offset Function() target;
  final Color fromColor;
  final Color toColor;
}

class _ExpressiveSplashScreenState extends State<ExpressiveSplashScreen>
    with TickerProviderStateMixin {
  final List<_SplashSourceState> _sources = <_SplashSourceState>[];
  final List<_SplashAnchorState> _anchors = <_SplashAnchorState>[];
  final GlobalKey _overlay = GlobalKey(debugLabel: 'expressive-splash');

  late final AnimationController _morph = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _ground = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  late final AnimationController _reveal = AnimationController.unbounded(
    vsync: this,
  );

  _Phase _phase = _Phase.mark;
  _SplashSourceState? _source;
  _SplashAnchorState? _anchor;
  _Handoff? _handoff;
  bool _scheduled = false;
  int _waited = 0;

  @override
  void initState() {
    super.initState();
    if (!widget.restoring) _schedule();
  }

  @override
  void didUpdateWidget(ExpressiveSplashScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.restoring) _schedule();
  }

  @override
  void dispose() {
    _morph.dispose();
    _ground.dispose();
    _reveal.dispose();
    super.dispose();
  }

  void _schedule() {
    if (_scheduled || _phase != _Phase.mark) return;
    _scheduled = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) => _tryHandoff())
      ..ensureVisualUpdate();
  }

  /// The [ExpressiveSplashScreenAnchor] that is on the screen now.
  _SplashAnchorState? _liveAnchor() {
    for (final anchor in _anchors.reversed) {
      if (!anchor.mounted) continue;
      final context = anchor.context;
      if (!TickerMode.valuesOf(context).enabled) continue;
      if (!(ModalRoute.of(context)?.isCurrent ?? true)) continue;
      final box = context.findRenderObject();
      if (box is RenderBox && box.attached && box.hasSize) return anchor;
    }
    return null;
  }

  void _tryHandoff() {
    if (!mounted) return;
    if (widget.restoring) {
      _scheduled = false;
      return;
    }
    if (ExpressiveMotion.of(context).reduceMotion) return _fade();
    final source = _sources.where((s) => s.mounted).lastOrNull;
    if (source == null) return _fade();
    final anchor = _liveAnchor();
    if (anchor != null) return _start(source, anchor);
    if (++_waited >= _anchorFrames) return _fade();
    SchedulerBinding.instance
      ..addPostFrameCallback((_) => _tryHandoff())
      ..scheduleFrame();
  }

  Rect? _rectOf(BuildContext context) {
    final overlay = _overlay.currentContext?.findRenderObject();
    final box = context.findRenderObject();
    if (overlay is! RenderBox || box is! RenderBox || !box.attached) {
      return null;
    }
    return MatrixUtils.transformRect(
      box.getTransformTo(overlay),
      Offset.zero & box.size,
    );
  }

  /// The outline of a shape with this [size].
  ExpressiveRoundedPolygon _polygon(
    ExpressiveMaterialShape? shape,
    ExpressiveCorner corner,
    Size size,
  ) {
    if (shape != null) {
      final unit = expressiveLibraryPolygon(shape);
      final b = unit.calculateBounds();
      final cx = (b[0] + b[2]) / 2;
      final cy = (b[1] + b[3]) / 2;
      return unit.transformed(
        (x, y) => ((x - cx) * size.width, (y - cy) * size.height),
      );
    }
    final r = context.expressiveTheme.shapes
        .corner(corner)
        .radiiOn(Offset.zero & size, Directionality.maybeOf(context));
    return ExpressiveRoundedPolygon.rectangle(
      width: size.width,
      height: size.height,
      // The rectangle's vertices run bottom-right, bottom-left, top-left,
      // top-right.
      perVertexRounding: <ExpressiveCornerRounding>[
        ExpressiveCornerRounding(radius: r.bottomRight.x),
        ExpressiveCornerRounding(radius: r.bottomLeft.x),
        ExpressiveCornerRounding(radius: r.topLeft.x),
        ExpressiveCornerRounding(radius: r.topRight.x),
      ],
    );
  }

  void _start(_SplashSourceState source, _SplashAnchorState anchor) {
    final from = _rectOf(source.context);
    final to = _rectOf(anchor.context);
    if (from == null || to == null || from.isEmpty || to.isEmpty) {
      return _fade();
    }
    final t = context.expressiveTheme;
    final fromColor = source.widget.color ?? t.colors.primary;
    var last = to.center;
    _handoff = _Handoff(
      morph: ExpressivePolygonMorph(
        _polygon(source.widget.shape, source.widget.corner, from.size),
        _polygon(anchor.widget.shape, anchor.widget.corner, to.size),
      ),
      from: from.center,
      target: () {
        final now = anchor.mounted ? _rectOf(anchor.context) : null;
        return last = now?.center ?? last;
      },
      fromColor: fromColor,
      toColor: anchor.widget.color ?? fromColor,
    );
    setState(() {
      _phase = _Phase.handoff;
      _source = source;
      _anchor = anchor;
    });
    final motion = ExpressiveMotion.of(context);
    _ground.springTo(0, motion.spring(ExpressiveMotionKey.defaultEffects));
    _morph.springTo(1, motion.spring(ExpressiveMotionKey.defaultSpatial)).then((
      _,
    ) {
      if (!mounted) return;
      _reveal
          .springTo(1, motion.spring(ExpressiveMotionKey.fastEffects))
          .then((_) => _finish());
    });
  }

  void _fade() {
    setState(() => _phase = _Phase.fade);
    _ground
        .springTo(
          0,
          ExpressiveMotion.of(context)
              .spring(ExpressiveMotionKey.defaultEffects),
        )
        .then((_) => _finish());
  }

  void _finish() {
    if (!mounted) return;
    setState(() {
      _phase = _Phase.done;
      _source = null;
      _anchor = null;
      _handoff = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final showing = _phase != _Phase.done;
    return _SplashScope(
      host: this,
      phase: _phase,
      source: _source,
      anchor: _anchor,
      child: Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          widget.child,
          if (showing)
            Positioned.fill(
              key: ExpressiveSplashScreen.overlayKey,
              child: _overlayOf(t),
            ),
        ],
      ),
    );
  }

  Widget _overlayOf(ExpressiveThemeData t) {
    final restoring = widget.restoring && _phase == _Phase.mark;
    Widget faded(Widget child) => AnimatedBuilder(
      animation: _ground,
      builder: (context, child) =>
          Opacity(opacity: _ground.value.clamp(0.0, 1.0), child: child),
      child: child,
    );
    Widget overlay = Stack(
      key: _overlay,
      fit: StackFit.expand,
      children: <Widget>[
        faded(ColoredBox(color: widget.mark.backgroundColor(t))),
        faded(_SplashFrame(restoring: restoring, child: widget.mark)),
        if (_handoff != null)
          CustomPaint(
            painter: _HandoffPainter(
              handoff: _handoff!,
              progress: _morph,
              reveal: _reveal,
            ),
          ),
      ],
    );
    if (_phase == _Phase.mark) {
      // The splash takes every touch while it stands; it announces the
      // restore and nothing else.
      overlay = Semantics(
        container: true,
        liveRegion: restoring,
        label: restoring
            ? widget.restoringLabel ??
                  ExpressiveLocalizations.of(context).loading
            : null,
        child: ExcludeSemantics(child: AbsorbPointer(child: overlay)),
      );
    } else {
      overlay = ExcludeSemantics(child: IgnorePointer(child: overlay));
    }
    return overlay;
  }
}

/// Draws the change from the mark to the widget of the first page.
class _HandoffPainter extends CustomPainter {
  _HandoffPainter({
    required this.handoff,
    required this.progress,
    required this.reveal,
  }) : super(repaint: Listenable.merge(<Listenable>[progress, reveal]));

  final _Handoff handoff;
  final Animation<double> progress;
  final Animation<double> reveal;

  final Path _path = Path();

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final to = handoff.target();
    handoff.morph.writePath(
      _path,
      t,
      dx: lerpDouble(handoff.from.dx, to.dx, t)!,
      dy: lerpDouble(handoff.from.dy, to.dy, t)!,
    );
    final color = Color.lerp(
      handoff.fromColor,
      handoff.toColor,
      t.clamp(0.0, 1.0),
    )!;
    final shown = 1 - reveal.value.clamp(0.0, 1.0);
    canvas.drawPath(
      _path,
      Paint()
        ..isAntiAlias = true
        ..color = color.withValues(alpha: color.a * shown),
    );
  }

  @override
  bool shouldRepaint(_HandoffPainter old) =>
      old.handoff != handoff ||
      old.progress != progress ||
      old.reveal != reveal;
}

/// Tells the mark whether the app is still starting.
class _SplashFrame extends InheritedWidget {
  const _SplashFrame({required this.restoring, required super.child});

  final bool restoring;

  static _SplashFrame? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SplashFrame>();

  @override
  bool updateShouldNotify(_SplashFrame oldWidget) =>
      restoring != oldWidget.restoring;
}

/// Gives the splash screen to its marks and widgets.
class _SplashScope extends InheritedWidget {
  const _SplashScope({
    required this.host,
    required this.phase,
    required this.source,
    required this.anchor,
    required super.child,
  });

  final _ExpressiveSplashScreenState host;
  final _Phase phase;
  final _SplashSourceState? source;
  final _SplashAnchorState? anchor;

  static _ExpressiveSplashScreenState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SplashScope>()?.host;

  static bool handingOff(BuildContext context, _SplashSourceState source) {
    final scope = context.dependOnInheritedWidgetOfExactType<_SplashScope>();
    return scope != null &&
        scope.phase == _Phase.handoff &&
        scope.source == source;
  }

  static bool landsOn(BuildContext context, _SplashAnchorState anchor) {
    final scope = context.dependOnInheritedWidgetOfExactType<_SplashScope>();
    return scope != null &&
        scope.phase == _Phase.handoff &&
        scope.anchor == anchor;
  }

  @override
  bool updateShouldNotify(_SplashScope oldWidget) =>
      host != oldWidget.host ||
      phase != oldWidget.phase ||
      source != oldWidget.source ||
      anchor != oldWidget.anchor;
}
