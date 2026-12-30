/// Toolbars: floating over a page, or along its bottom.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart' show SpringSimulation;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawToolbar;

import '../component_themes.dart';
import '../parts/corners.dart';
import '../parts/style_side.dart';
import '../parts/styled_content.dart';
import '../elevation.dart';
import '../motion.dart';
import '../states.dart';
import '../strings.dart';
import '../theme.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/docked_toolbar_tokens.g.dart';
import '../internal/tokens/fab_baseline_tokens.g.dart';
import '../internal/tokens/fab_medium_tokens.g.dart';
import '../internal/tokens/floating_toolbar_tokens.g.dart';
import '../internal/tokens/keys.g.dart';
import '../parts/style_layers.dart';
import '../parts/child_widgets.dart';

// ---------------------------------------------------------------------------
// Colours and positions
// ---------------------------------------------------------------------------

/// The colours of a toolbar.
enum ExpressiveToolbarKind {
  /// The usual colours.
  standard(
    ExpressiveFloatingToolbarTokens.standardContainerColor,
    ExpressiveColorRole.primaryContainer,
  ),

  /// Stronger colours, for the most important toolbar of a page.
  vibrant(
    ExpressiveFloatingToolbarTokens.vibrantContainerColor,
    ExpressiveColorRole.tertiaryContainer,
  );

  const ExpressiveToolbarKind(this.container, this.fabContainer);

  /// The background of the toolbar.
  final ExpressiveColorRole container;

  /// The background of the button beside it.
  final ExpressiveColorRole fabContainer;
}

/// At which end of a floating toolbar its button is.
enum ExpressiveToolbarFabPosition {
  /// At the start, or above an upright toolbar.
  start,

  /// At the end, or below an upright toolbar.
  end,
}

/// How a docked toolbar spreads its buttons.
enum ExpressiveDockedToolbarArrangement {
  /// Over the whole width.
  spaceBetween,

  /// Together in the middle.
  fixed,
}

/// The colour of the text and icons on [container].
Color _contentFor(BuildContext context, Color container) {
  final colors = context.expressiveTheme.colors;
  return colors.contentColorFor(container) ?? colors.onSurface;
}

/// [dp] rounded down to whole pixels of the screen.
double _floorToPixels(double dp, double ratio) =>
    ((dp * ratio) + 1e-6).floorToDouble() / ratio;

/// [dp] rounded to whole pixels of the screen.
double _roundToPixels(double dp, double ratio) =>
    (dp * ratio).roundToDouble() / ratio;

// ---------------------------------------------------------------------------
// Floating toolbar
// ---------------------------------------------------------------------------

/// A toolbar that floats over a page. Keep [screenOffset] between it and the
/// edge of the screen.
///
/// With [expanded] false, it hides [leading] and [trailing], or with a
/// [floatingActionButton] everything but that button. To follow the scrolling
/// of the page, use an [ExpressiveToolbarScrollBehavior] or an
/// [ExpressiveToolbarScrollExpansion].
class ExpressiveFloatingToolbar extends StatefulWidget {
  /// A toolbar with [children].
  const ExpressiveFloatingToolbar({
    required this.children,
    this.expanded = true,
    this.axis = Axis.horizontal,
    this.kind = ExpressiveToolbarKind.standard,
    this.style,
    this.leading = const <Widget>[],
    this.trailing = const <Widget>[],
    this.floatingActionButton,
    this.fabPosition = ExpressiveToolbarFabPosition.end,
    this.scrollBehavior,
    this.expandedElevation,
    this.collapsedElevation,
    this.semanticLabel,
    this.expandActionLabel,
    this.collapseActionLabel,
    super.key,
  }) : assert(
         floatingActionButton == null ||
             (leading.length == 0 && trailing.length == 0),
         'A toolbar with a FAB has no leading or trailing content: the '
         'whole toolbar collapses into the FAB.',
       );

  /// The buttons that are always shown, usually `ExpressiveIconButton`s.
  final List<Widget> children;

  /// Whether all of it is shown.
  final bool expanded;

  /// Whether it goes across or down.
  final Axis axis;

  /// The colours.
  final ExpressiveToolbarKind kind;

  /// Its style, over [ExpressiveThemeData.toolbarTheme].
  final ExpressiveComponentThemeData? style;

  /// More buttons before [children], only shown while [expanded]. Don't use it
  /// with a [floatingActionButton].
  final List<Widget> leading;

  /// More buttons after [children], only shown while [expanded]. Don't use it
  /// with a [floatingActionButton].
  final List<Widget> trailing;

  /// The button beside it, an [ExpressiveToolbarFab].
  final Widget? floatingActionButton;

  /// At which end the button is.
  final ExpressiveToolbarFabPosition fabPosition;

  /// Moves it off the screen while the page scrolls down.
  final ExpressiveToolbarScrollBehavior? scrollBehavior;

  /// The shadow while [expanded].
  final ExpressiveElevationLevel? expandedElevation;

  /// The shadow while not [expanded].
  final ExpressiveElevationLevel? collapsedElevation;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The name of the action that opens it, for a screen reader.
  final String? expandActionLabel;

  /// The name of the action that closes it, for a screen reader.
  final String? collapseActionLabel;

  /// Its height, or the width of an upright toolbar.
  static const double containerSize =
      ExpressiveFloatingToolbarTokens.containerHeight;

  /// The space to keep between it and the edge of the screen.
  static const double screenOffset =
      ExpressiveFloatingToolbarTokens.containerExternalPadding;

  @override
  State<ExpressiveFloatingToolbar> createState() =>
      _ExpressiveFloatingToolbarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: true))
      ..add(
        DiagnosticsProperty<Axis>('axis', axis, defaultValue: Axis.horizontal),
      )
      ..add(
        EnumProperty<ExpressiveToolbarKind>(
          'kind',
          kind,
          defaultValue: ExpressiveToolbarKind.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveToolbarFabPosition>(
          'fabPosition',
          fabPosition,
          defaultValue: ExpressiveToolbarFabPosition.end,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveToolbarScrollBehavior?>(
          'scrollBehavior',
          scrollBehavior,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveElevationLevel>(
          'expandedElevation',
          expandedElevation,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveElevationLevel>(
          'collapsedElevation',
          collapsedElevation,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        StringProperty(
          'expandActionLabel',
          expandActionLabel,
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty(
          'collapseActionLabel',
          collapseActionLabel,
          defaultValue: null,
        ),
      );
  }
}

class _ExpressiveFloatingToolbarState extends State<ExpressiveFloatingToolbar> {
  /// Whether a screen reader has closed it.
  bool _forceCollapse = false;

  Map<CustomSemanticsAction, VoidCallback> _actions(bool expanded) =>
      <CustomSemanticsAction, VoidCallback>{
        CustomSemanticsAction(
          label: expanded
              ? widget.collapseActionLabel ??
                    ExpressiveLocalizations.of(context).toolbarCollapse
              : widget.expandActionLabel ??
                    ExpressiveLocalizations.of(context).toolbarExpand,
        ): () =>
            setState(() => _forceCollapse = expanded),
      };

  @override
  Widget build(BuildContext context) {
    final touchExploration = MediaQuery.accessibleNavigationOf(context);
    final expanded = !_forceCollapse && (touchExploration || widget.expanded);
    final t = context.expressiveTheme;
    final container = t.colors.role(widget.kind.container);
    final content = _contentFor(context, container);
    final shape = t.shapes.of(ExpressiveFloatingToolbarTokens.containerShape);
    final withFab = widget.floatingActionButton != null;
    final expandedElevation =
        widget.expandedElevation ??
        (withFab
            ? ExpressiveElevationLevel.level1
            : ExpressiveElevationLevel.level0);
    final collapsedElevation =
        widget.collapsedElevation ?? ExpressiveElevationLevel.level0;

    Widget toolbar = withFab
        ? _withFab(
            context,
            expanded: expanded,
            container: container,
            content: content,
            shape: shape,
            expandedElevation: expandedElevation,
            collapsedElevation: collapsedElevation,
          )
        : _plain(
            expanded: expanded,
            container: container,
            content: content,
            shape: shape,
            elevation: expanded ? expandedElevation : collapsedElevation,
          );
    final behavior = touchExploration ? null : widget.scrollBehavior;
    if (behavior != null) {
      toolbar = _ScrollExit(
        behavior: behavior,
        docked: false,
        motion: ExpressiveFloatingToolbarBehavior.snapMotion,
        child: toolbar,
      );
    }
    // The action row is the named toolbar (RawToolbar, one Tab stop); the
    // FAB stands outside it, its own stop, as Material 3's.
    return toolbar;
  }

  /// The toolbar without a button beside it.
  Widget _plain({
    required bool expanded,
    required Color container,
    required Color content,
    required OutlinedBorder shape,
    required ExpressiveElevationLevel elevation,
  }) {
    final axis = widget.axis;
    final horizontal = axis == Axis.horizontal;
    return ExpressiveSurface(
      style: widget.style,
      componentStyle: context.expressiveTheme.toolbarTheme,
      padding: _floatingPadding,
      shape: shape,
      color: container,
      contentColor: content,
      shadowElevation: elevation,
      elevationMotion: ExpressiveFloatingToolbarBehavior.expandMotion,
      child: ConstrainedBox(
        constraints: horizontal
            ? BoxConstraints(
                minHeight: context.expressiveTheme.density.height(48),
              )
            : BoxConstraints(
                minWidth: context.expressiveTheme.density.width(48),
              ),
        child: RawToolbar(
          orientation: axis,
          semanticLabel: widget.semanticLabel,
          child: SingleChildScrollView(
            scrollDirection: axis,
            child: Flex(
              direction: axis,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (widget.leading.isNotEmpty)
                  _Expand(
                    visible: expanded,
                    axis: axis,
                    // Leading content expands from its start and shrinks
                    // towards the end (horizontal); from and towards the
                    // bottom (vertical).
                    enter: horizontal
                        ? AlignmentDirectional.centerStart
                        : AlignmentDirectional.bottomCenter,
                    exit: horizontal
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.bottomCenter,
                    child: _line(axis, widget.leading),
                  ),
                Semantics(
                  customSemanticsActions: _actions(expanded),
                  child: _line(axis, widget.children),
                ),
                if (widget.trailing.isNotEmpty)
                  _Expand(
                    visible: expanded,
                    axis: axis,
                    enter: horizontal
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.topCenter,
                    exit: horizontal
                        ? AlignmentDirectional.centerStart
                        : AlignmentDirectional.topCenter,
                    child: _line(axis, widget.trailing),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The toolbar with a button beside it.
  Widget _withFab(
    BuildContext context, {
    required bool expanded,
    required Color container,
    required Color content,
    required OutlinedBorder shape,
    required ExpressiveElevationLevel expandedElevation,
    required ExpressiveElevationLevel collapsedElevation,
  }) {
    final axis = widget.axis;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final body = NotificationListener<ScrollNotification>(
      // The toolbar's own overflow scroll is no page scroll.
      onNotification: (_) => true,
      child: SingleChildScrollView(
        scrollDirection: axis,
        child: RawToolbar(
          orientation: axis,
          semanticLabel: widget.semanticLabel,
          child: _line(axis, widget.children),
        ),
      ),
    );
    final theme = context.expressiveTheme;
    final resolved = theme.toolbarTheme.layeredUnder(widget.style);
    const states = <WidgetState>{};
    final supplied = resolved.outlineIn(theme, states);
    final side =
        expressiveStyleSide(resolved.side, states) ??
        BorderSide.none.copyWith(
          color: expressiveStyleOutline(resolved.outline, states),
          style: expressiveStyleOutline(resolved.outline, states) == null
              ? null
              : BorderStyle.solid,
        );
    final padding =
        (resolved.padding
                ?.resolve(states)
                ?.resolve(Directionality.of(context)) ??
            theme.density.padding(
              _floatingPadding.resolve(Directionality.of(context)),
            )) +
        (supplied
                ?.copyWith(side: side)
                .dimensions
                .resolve(Directionality.of(context)) ??
            EdgeInsets.zero);
    final minimum = resolved.minimumSize?.resolve(states);
    final containerSize = math.max(
      axis == Axis.horizontal ? minimum?.height ?? 0 : minimum?.width ?? 0,
      48 + (axis == Axis.horizontal ? padding.vertical : padding.horizontal),
    );
    final fab = Semantics(
      customSemanticsActions: _actions(expanded),
      child: widget.floatingActionButton,
    );
    return ExpressiveSpringValue(
      value: expanded ? 1 : 0,
      motion: ExpressiveFloatingToolbarBehavior.expandMotion,
      builder: (context, progress, _) => _ToolbarWithFab(
        axis: axis,
        containerSize: containerSize,
        progress: progress,
        fabPosition: widget.fabPosition,
        devicePixelRatio: ratio,
        textDirection: Directionality.of(context),
        children: <Widget>[
          _ToolbarBody(
            style: widget.style,
            shape: shape,
            color: container,
            contentColor: content,
            elevation:
                lerpDouble(
                  collapsedElevation.dp,
                  expandedElevation.dp,
                  math.min(progress, 1),
                ) ??
                0,
            child: body,
          ),
          fab,
        ],
      ),
    );
  }
}

/// The space around the buttons.
const EdgeInsetsDirectional _floatingPadding = EdgeInsetsDirectional.fromSTEB(
  ExpressiveFloatingToolbarTokens.containerLeadingSpace,
  ExpressiveFloatingToolbarTokens.containerLeadingSpace,
  ExpressiveFloatingToolbarTokens.containerTrailingSpace,
  ExpressiveFloatingToolbarTokens.containerTrailingSpace,
);

/// The buttons in a row or a column.
Widget _line(Axis axis, List<Widget> children) =>
    Flex(direction: axis, mainAxisSize: MainAxisSize.min, children: children);

/// Shows and hides [child] with an animation.
class _Expand extends StatelessWidget {
  const _Expand({
    required this.visible,
    required this.axis,
    required this.enter,
    required this.exit,
    required this.child,
  });

  final bool visible;
  final Axis axis;
  final AlignmentDirectional enter;
  final AlignmentDirectional exit;
  final Widget child;

  @override
  Widget build(BuildContext context) => ExpressiveSpringValue(
    value: visible ? 1 : 0,
    motion: ExpressiveFloatingToolbarBehavior.expandMotion,
    child: child,
    builder: (context, share, child) {
      if (!visible && share <= 0) return const SizedBox.shrink();
      final factor = math.max(0.0, share);
      return ClipRect(
        child: Align(
          alignment: visible ? enter : exit,
          // Shrink-wrap the cross axis too: an Align without a factor
          // grows to the toolbar's loose cross-axis maximum (the whole
          // 96dp crop, not the 64dp container).
          widthFactor: axis == Axis.horizontal ? factor : 1,
          heightFactor: axis == Axis.vertical ? factor : 1,
          child: child,
        ),
      );
    },
  );
}

/// The surface of a toolbar with a button beside it.
class _ToolbarBody extends StatelessWidget {
  const _ToolbarBody({
    required this.style,
    required this.shape,
    required this.color,
    required this.contentColor,
    required this.elevation,
    required this.child,
  });

  final ExpressiveComponentThemeData? style;
  final OutlinedBorder shape;
  final Color color;
  final Color contentColor;
  final double elevation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    final theme = context.expressiveTheme;
    final resolved = theme.toolbarTheme.layeredUnder(style);
    const states = <WidgetState>{};
    final supplied = resolved.outlineIn(theme, states);
    final side =
        expressiveStyleSide(resolved.side, states) ??
        BorderSide.none.copyWith(
          color: expressiveStyleOutline(resolved.outline, states),
        );
    final shape =
        (supplied ??
                expressiveCornersOver(
                  theme,
                  resolved.corners?.resolve(states),
                  this.shape,
                ))
            .copyWith(side: side);
    final color = Color.alphaBlend(
      resolved.overlayColor?.resolve(states) ?? expressiveTransparent,
      resolved.backgroundColor?.resolve(states) ?? this.color,
    );
    final contentColor =
        resolved.foregroundColor?.resolve(states) ?? this.contentColor;
    final padding =
        (resolved.padding?.resolve(states)?.resolve(direction) ??
            theme.density.padding(_floatingPadding.resolve(direction))) +
        (supplied == null &&
                expressiveStyleSide(resolved.side, states) == null &&
                expressiveStyleOutline(resolved.outline, states) == null
            ? EdgeInsets.zero
            : shape.dimensions.resolve(direction));
    final minimum = resolved.minimumSize?.resolve(states);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: minimum?.width ?? 0,
        minHeight: minimum?.height ?? 0,
      ),
      child: CustomPaint(
        painter: _BodyPainter(
          shape: shape,
          color: color,
          elevation: context.expressiveTheme.elevation,
          elevationDp: elevation,
          textDirection: direction,
        ),
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: shape, textDirection: direction),
          child: IconTheme.merge(
            data: IconThemeData(
              color: resolved.iconColor?.resolve(states) ?? contentColor,
              size: resolved.iconSize?.resolve(states),
            ),
            child: DefaultTextStyle.merge(
              style: (resolved.textStyle?.resolve(states) ?? const TextStyle())
                  .copyWith(color: contentColor),
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _BodyPainter extends CustomPainter {
  const _BodyPainter({
    required this.shape,
    required this.color,
    required this.elevation,
    required this.elevationDp,
    required this.textDirection,
  });

  final OutlinedBorder shape;
  final Color color;
  final ExpressiveElevation elevation;
  final double elevationDp;
  final TextDirection? textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final path = shape.getOuterPath(
      Offset.zero & size,
      textDirection: textDirection,
    );
    elevation.paintShapeShadow(
      canvas,
      shape,
      Offset.zero & size,
      elevationDp,
      textDirection: textDirection,
    );
    canvas.drawPath(path, Paint()..color = color);
    shape.paint(canvas, Offset.zero & size, textDirection: textDirection);
  }

  @override
  bool shouldRepaint(_BodyPainter old) =>
      old.shape != shape ||
      old.color != color ||
      old.elevation != elevation ||
      old.elevationDp != elevationDp ||
      old.textDirection != textDirection;
}

/// Places the toolbar and the button beside it.
class _ToolbarWithFab extends MultiChildRenderObjectWidget {
  const _ToolbarWithFab({
    required this.axis,
    required this.containerSize,
    required this.progress,
    required this.fabPosition,
    required this.devicePixelRatio,
    required this.textDirection,
    required super.children,
  });

  final Axis axis;
  final double containerSize;
  final double progress;
  final ExpressiveToolbarFabPosition fabPosition;
  final double devicePixelRatio;
  final TextDirection textDirection;

  @override
  _RenderToolbarWithFab createRenderObject(BuildContext context) =>
      _RenderToolbarWithFab(
        axis: axis,
        containerSize: containerSize,
        progress: progress,
        fabPosition: fabPosition,
        devicePixelRatio: devicePixelRatio,
        textDirection: textDirection,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderToolbarWithFab renderObject,
  ) {
    renderObject
      ..axis = axis
      ..containerSize = containerSize
      ..progress = progress
      ..fabPosition = fabPosition
      ..devicePixelRatio = devicePixelRatio
      ..textDirection = textDirection;
  }
}

class _ToolbarWithFabParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderToolbarWithFab extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ToolbarWithFabParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ToolbarWithFabParentData> {
  _RenderToolbarWithFab({
    required this._axis,
    required this._containerSize,
    required this._progress,
    required this._fabPosition,
    required this._devicePixelRatio,
    required this._textDirection,
  });

  double _containerSize;
  set containerSize(double value) {
    if (value == _containerSize) return;
    _containerSize = value;
    markNeedsLayout();
  }

  Axis _axis;
  set axis(Axis value) {
    if (value == _axis) return;
    _axis = value;
    markNeedsLayout();
  }

  double _progress;
  set progress(double value) {
    if (value == _progress) return;
    _progress = value;
    markNeedsLayout();
  }

  ExpressiveToolbarFabPosition _fabPosition;
  set fabPosition(ExpressiveToolbarFabPosition value) {
    if (value == _fabPosition) return;
    _fabPosition = value;
    markNeedsLayout();
  }

  double _devicePixelRatio;
  set devicePixelRatio(double value) {
    if (value == _devicePixelRatio) return;
    _devicePixelRatio = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  /// The least and the greatest size of the button.
  static const double _fabMin = ExpressiveFabBaselineTokens.containerWidth;
  static const double _fabMax = ExpressiveFabMediumTokens.containerWidth;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ToolbarWithFabParentData) {
      child.parentData = _ToolbarWithFabParentData();
    }
  }

  RenderBox get _toolbar => firstChild!;
  RenderBox get _fab => lastChild!;

  bool get _horizontal => _axis == Axis.horizontal;

  double _px(double dp) => _roundToPixels(dp, _devicePixelRatio);

  /// The full length of the toolbar.
  double _toolbarLength() {
    final container = _px(_containerSize);
    return _px(
      _horizontal
          ? _toolbar.getMaxIntrinsicWidth(container)
          : _toolbar.getMaxIntrinsicHeight(container),
    );
  }

  /// The full length with the button.
  double _length() =>
      _toolbarLength() +
      _px(ExpressiveFloatingToolbarBehavior.toolbarToFabGap) +
      _px(_fabMin);

  /// The height, or the width of an upright toolbar.
  double _across(BoxConstraints constraints) => _horizontal
      ? (constraints.minHeight == 0
            ? math.min(math.max(_fabMax, _containerSize), constraints.maxHeight)
            : constraints.minHeight)
      : (constraints.minWidth == 0
            ? math.min(math.max(_fabMax, _containerSize), constraints.maxWidth)
            : constraints.minWidth);

  @override
  double computeMinIntrinsicWidth(double height) =>
      _horizontal ? _length() : _fabMax;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      computeMinIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _horizontal ? _fabMax : _length();

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final across = _across(constraints);
    return constraints.constrain(
      _horizontal ? Size(_length(), across) : Size(across, _length()),
    );
  }

  @override
  void performLayout() {
    final constraints = this.constraints;
    final ratio = _devicePixelRatio;
    // The FAB is at its smallest when the toolbar is fully expanded.
    final fabSide = _px(lerpDouble(_fabMin, _fabMax, 1 - _progress)!);
    _fab.layout(
      BoxConstraints.tight(Size.square(fabSide)),
      parentUsesSize: true,
    );

    size = computeDryLayout(constraints);
    final available =
        (_horizontal ? size.width : size.height) -
        fabSide -
        _px(ExpressiveFloatingToolbarBehavior.toolbarToFabGap);
    final full = math.min(_toolbarLength(), math.max(0.0, available));
    final target = math.max(0.0, _floorToPixels(full * _progress, ratio));
    final container = _px(_containerSize);
    if (_horizontal) {
      _toolbar.layout(
        BoxConstraints(
          maxWidth: math.min(target, constraints.maxWidth),
          minHeight: math.min(container, size.height),
          maxHeight: constraints.maxHeight,
        ),
        parentUsesSize: true,
      );
    } else {
      _toolbar.layout(
        BoxConstraints(
          minWidth: math.min(container, size.width),
          maxWidth: constraints.maxWidth,
          maxHeight: math.min(target, constraints.maxHeight),
        ),
        parentUsesSize: true,
      );
    }

    final atEnd = _fabPosition == ExpressiveToolbarFabPosition.end;
    final toolbar = _toolbar.size;
    final fab = _fab.size;
    Offset toolbarAt;
    Offset fabAt;
    if (_horizontal) {
      var fabX = atEnd ? size.width - fab.width : 0.0;
      var toolbarX = atEnd ? full - toolbar.width : size.width - full;
      // `placeRelative`: mirrored right to left.
      if (_textDirection == TextDirection.rtl) {
        fabX = size.width - fabX - fab.width;
        toolbarX = size.width - toolbarX - toolbar.width;
      }
      toolbarAt = Offset(
        toolbarX,
        _floorToPixels((size.height - toolbar.height) / 2, ratio),
      );
      fabAt = Offset(
        fabX,
        _floorToPixels((size.height - fab.height) / 2, ratio),
      );
    } else {
      toolbarAt = Offset(
        _floorToPixels((size.width - toolbar.width) / 2, ratio),
        atEnd ? full - toolbar.height : size.height - full,
      );
      fabAt = Offset(
        _floorToPixels((size.width - fab.width) / 2, ratio),
        atEnd ? size.height - fab.height : 0.0,
      );
    }
    (_toolbar.parentData! as _ToolbarWithFabParentData).offset = toolbarAt;
    (_fab.parentData! as _ToolbarWithFabParentData).offset = fabAt;
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

// ---------------------------------------------------------------------------
// The toolbar's FAB
// ---------------------------------------------------------------------------

/// The button beside an [ExpressiveFloatingToolbar].
class ExpressiveToolbarFab extends StatelessWidget {
  /// A button with [icon].
  const ExpressiveToolbarFab({
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.kind = ExpressiveToolbarKind.standard,
    this.style,
    this.tooltip,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// The icon.
  final Widget icon;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The colours. Take those of the toolbar.
  final ExpressiveToolbarKind kind;

  /// Its style, over [ExpressiveThemeData.floatingActionButtonTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The tooltip; null for none.
  final String? tooltip;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final container = t.colors.role(kind.fabContainer);
    return ExpressivePressable(
      style: style,
      componentStyle: t.floatingActionButtonTheme,
      shapes: ExpressivePressShapes.all(
        t.shapes.of(ExpressiveFabBaselineTokens.containerShape),
      ),
      motion: ExpressiveFloatingActionButtonBehavior.expandSizeMotion,
      color: container,
      contentColor: _contentFor(context, container),
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      tooltip: tooltip,
      // `FloatingActionButtonDefaults.elevation(Level2, Level2, Level2,
      // Level3)` in both toolbar FABs.
      elevation: const ExpressiveStateElevation(
        rest: ExpressiveElevationLevel.level2,
        pressed: ExpressiveElevationLevel.level2,
        focused: ExpressiveElevationLevel.level2,
        hovered: ExpressiveElevationLevel.level3,
      ),
      elevationMotion: ExpressiveMotionKey.fastEffects,
      minimumInteractiveSize: false,
      focusNode: focusNode,
      autofocus: autofocus,
      child: SizedBox.expand(
        child: ExpressiveStyledContent(
          iconSize: ExpressiveFabBaselineTokens.iconSize,
          child: expressivePlainIconChild(icon),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        EnumProperty<ExpressiveToolbarKind>(
          'kind',
          kind,
          defaultValue: ExpressiveToolbarKind.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('tooltip', tooltip, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

// ---------------------------------------------------------------------------
// Docked toolbar
// ---------------------------------------------------------------------------

/// A toolbar along the bottom of a page.
class ExpressiveDockedToolbar extends StatelessWidget {
  /// A toolbar with [children].
  const ExpressiveDockedToolbar({
    required this.children,
    this.kind = ExpressiveToolbarKind.standard,
    this.style,
    this.arrangement = ExpressiveDockedToolbarArrangement.spaceBetween,
    this.scrollBehavior,
    this.safeArea = true,
    this.semanticLabel,
    super.key,
  });

  /// The actions, in order.
  final List<Widget> children;

  /// The colours.
  final ExpressiveToolbarKind kind;

  /// Its style, over [ExpressiveThemeData.toolbarTheme].
  final ExpressiveComponentThemeData? style;

  /// How the buttons are spread.
  final ExpressiveDockedToolbarArrangement arrangement;

  /// Hides it while the page scrolls down.
  final ExpressiveToolbarScrollBehavior? scrollBehavior;

  /// Whether it keeps the space of the system's bar free by itself.
  final bool safeArea;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final container = t.colors.role(
      kind == ExpressiveToolbarKind.standard
          ? ExpressiveDockedToolbarTokens.containerColor
          : kind.container,
    );
    final insets = safeArea
        ? MediaQuery.paddingOf(context).copyWith(top: 0)
        : EdgeInsets.zero;
    final fixed = arrangement == ExpressiveDockedToolbarArrangement.fixed;
    Widget row = RawToolbar(
      semanticLabel: semanticLabel,
      child: Row(
        mainAxisAlignment: fixed
            ? MainAxisAlignment.center
            : MainAxisAlignment.spaceBetween,
        spacing: fixed ? ExpressiveDockedToolbarTokens.containerMaxSpacing : 0,
        children: children,
      ),
    );
    if (safeArea) {
      row = MediaQuery.removePadding(
        context: context,
        removeLeft: true,
        removeRight: true,
        removeBottom: true,
        child: row,
      );
    }
    Widget bar = ExpressiveSurface(
      style: style,
      componentStyle: t.toolbarTheme,
      padding: const EdgeInsetsDirectional.only(
        start: ExpressiveDockedToolbarTokens.containerLeadingSpace,
        end: ExpressiveDockedToolbarTokens.containerTrailingSpace,
      ),
      shape: t.shapes.of(ExpressiveDockedToolbarTokens.containerShape),
      color: container,
      contentColor: _contentFor(context, container),
      child: Padding(
        padding: insets,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: t.density.height(
              ExpressiveDockedToolbarTokens.containerHeight,
            ),
          ),
          child: SizedBox(width: double.infinity, child: row),
        ),
      ),
    );
    final behavior = MediaQuery.accessibleNavigationOf(context)
        ? null
        : scrollBehavior;
    if (behavior != null) {
      bar = _ScrollExit(
        behavior: behavior,
        docked: true,
        motion: ExpressiveDockedToolbarBehavior.snapMotion,
        child: bar,
      );
    }
    return bar;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<ExpressiveToolbarKind>(
          'kind',
          kind,
          defaultValue: ExpressiveToolbarKind.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveDockedToolbarArrangement>(
          'arrangement',
          arrangement,
          defaultValue: ExpressiveDockedToolbarArrangement.spaceBetween,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveToolbarScrollBehavior?>(
          'scrollBehavior',
          scrollBehavior,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool>('safeArea', safeArea, defaultValue: true))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// ---------------------------------------------------------------------------
// Scroll behaviours
// ---------------------------------------------------------------------------

/// Hides a toolbar while its page scrolls down, and shows it again when it
/// scrolls up. Dispose it yourself.
///
/// Put a `NotificationListener` with [handleScrollNotification] around what
/// scrolls. Use one for each toolbar.
class ExpressiveToolbarScrollBehavior extends ChangeNotifier {
  /// Hides a toolbar in the [exitDirection].
  ExpressiveToolbarScrollBehavior({this.exitDirection = AxisDirection.down});

  /// The direction in which a floating toolbar goes. A docked one always goes
  /// down.
  final AxisDirection exitDirection;

  double _offset = 0;
  double _offsetLimit = double.negativeInfinity;
  _ScrollExitState? _client;

  /// How far the toolbar has moved: 0, or a negative number down to
  /// [offsetLimit].
  double get offset => _offset;

  /// How far the toolbar has to move to be hidden, as a negative number. It is
  /// infinite before the toolbar is laid out.
  double get offsetLimit => _offsetLimit;

  /// How much of the toolbar is hidden, from 0 to 1.
  double get collapsedFraction =>
      _offsetLimit == 0 || _offsetLimit.isInfinite ? 0 : _offset / _offsetLimit;

  void _setOffset(double value) {
    final clamped = math.min(0.0, math.max(_offsetLimit, value));
    if (clamped == _offset) return;
    _offset = clamped;
    notifyListeners();
  }

  /// Shows the toolbar at once.
  void show() {
    _client?._stop();
    _setOffset(0);
  }

  /// Give it to the `onNotification` of a `NotificationListener` around what
  /// scrolls.
  bool handleScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    final client = _client;
    if (notification is ScrollStartNotification) {
      client?._stop();
    } else if (notification is ScrollUpdateNotification) {
      final advanced = _advanced(notification);
      if (advanced != 0) {
        client?._stop();
        client?._refreshLimit();
        // `state.offset += consumed.y`: Compose's consumed y is negative
        // while the content moves up the screen, which takes the toolbar
        // off.
        final up = notification.metrics.axisDirection == AxisDirection.up;
        _setOffset(_offset + (up ? advanced : -advanced));
      }
    } else if (notification is ScrollEndNotification) {
      client?._settle();
    }
    return false;
  }
}

/// How far the page has scrolled in [n].
double _advanced(ScrollUpdateNotification n) {
  final m = n.metrics;
  final delta = n.scrollDelta ?? 0;
  double clamp(double v) =>
      math.min(m.maxScrollExtent, math.max(m.minScrollExtent, v));
  return clamp(m.pixels) - clamp(m.pixels - delta);
}

/// Moves [child] as the [ExpressiveToolbarScrollBehavior] says.
class _ScrollExit extends StatefulWidget {
  const _ScrollExit({
    required this.behavior,
    required this.docked,
    required this.motion,
    required this.child,
  });

  final ExpressiveToolbarScrollBehavior behavior;
  final bool docked;
  final ExpressiveMotionKey motion;
  final Widget child;

  @override
  State<_ScrollExit> createState() => _ScrollExitState();
}

class _ScrollExitState extends State<_ScrollExit>
    with SingleTickerProviderStateMixin {
  late final AnimationController _snap = AnimationController.unbounded(
    vsync: this,
  )..addListener(() => widget.behavior._setOffset(_snap.value));

  @override
  void initState() {
    super.initState();
    widget.behavior._client = this;
  }

  @override
  void didUpdateWidget(_ScrollExit oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.behavior != widget.behavior) {
      if (oldWidget.behavior._client == this) {
        oldWidget.behavior._client = null;
      }
      widget.behavior._client = this;
    }
  }

  @override
  void dispose() {
    if (widget.behavior._client == this) widget.behavior._client = null;
    _snap.dispose();
    super.dispose();
  }

  void _stop() {
    if (_snap.isAnimating) _snap.stop();
  }

  /// Finds how far a floating toolbar has to move.
  void _refreshLimit() {
    if (widget.docked || !mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final parent = box.parent;
    final Offset origin;
    final Size area;
    if (parent is RenderBox && parent.hasSize) {
      origin = box.localToGlobal(Offset.zero, ancestor: parent);
      area = parent.size;
    } else {
      origin = box.localToGlobal(Offset.zero);
      area = MediaQuery.sizeOf(context);
    }
    final extent = switch (widget.behavior.exitDirection) {
      AxisDirection.down => area.height - origin.dy,
      AxisDirection.up => box.size.height + origin.dy,
      AxisDirection.right => area.width - origin.dx,
      AxisDirection.left => box.size.width + origin.dx,
    };
    widget.behavior._offsetLimit = -math.max(0.0, extent);
  }

  /// Shows or hides a toolbar that has stopped in between.
  void _settle() {
    final b = widget.behavior;
    final fraction = b.collapsedFraction;
    if (fraction < 0.01 || fraction == 1) return;
    if (b.offset < 0 && b.offset > b.offsetLimit) {
      final target = fraction < 0.5 ? 0.0 : b.offsetLimit;
      _snap.value = b.offset;
      _snap
          .animateWith(
            SpringSimulation(
              ExpressiveMotion.of(context).spring(widget.motion),
              b.offset,
              target,
              0,
            ),
          )
          // A spring lands within its tolerance: end exactly on the target,
          // as Compose's animateTo does.
          // (A stopped snap never completes.)
          .then((_) => b._setOffset(target));
    }
  }

  /// Sets how far a docked toolbar has to move.
  void _onHeight(double height) => widget.behavior._offsetLimit = -height;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.behavior,
    builder: (context, child) {
      final offset = widget.behavior.offset;
      final Widget moved;
      if (widget.docked) {
        moved = _HeightOffset(
          offset: offset,
          onHeight: _onHeight,
          child: child,
        );
      } else {
        final shift = switch (widget.behavior.exitDirection) {
          AxisDirection.down => Offset(0, -offset),
          AxisDirection.up => Offset(0, offset),
          AxisDirection.right => Offset(-offset, 0),
          AxisDirection.left => Offset(offset, 0),
        };
        moved = Transform.translate(offset: shift, child: child);
      }
      // An offscreen toolbar is not keyboard-focusable.
      return ExcludeFocus(excluding: offset != 0, child: moved);
    },
    child: widget.child,
  );
}

/// A docked toolbar while only a part of it is shown.
class _HeightOffset extends SingleChildRenderObjectWidget {
  const _HeightOffset({
    required this.offset,
    required this.onHeight,
    super.child,
  });

  final double offset;
  final ValueChanged<double> onHeight;

  @override
  _RenderHeightOffset createRenderObject(BuildContext context) =>
      _RenderHeightOffset(offset, onHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHeightOffset renderObject,
  ) {
    renderObject
      ..offset = offset
      ..onHeight = onHeight;
  }
}

class _RenderHeightOffset extends RenderProxyBox {
  _RenderHeightOffset(this._offset, this.onHeight);

  double _offset;
  set offset(double value) {
    if (value == _offset) return;
    _offset = value;
    markNeedsLayout();
  }

  ValueChanged<double> onHeight;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints.loosen(), parentUsesSize: true);
    onHeight(child.size.height);
    size = constraints.constrain(
      Size(child.size.width, math.max(0, child.size.height + _offset)),
    );
  }
}

/// Closes a floating toolbar while its page scrolls down, and opens it again
/// when it scrolls up.
///
/// In [builder], put the child and the toolbar in a `Stack`, and give the
/// toolbar the `expanded` value.
class ExpressiveToolbarScrollExpansion extends StatefulWidget {
  /// A toolbar that follows the scrolling of [child].
  const ExpressiveToolbarScrollExpansion({
    required this.builder,
    required this.child,
    this.initiallyExpanded = true,
    this.expandThreshold =
        ExpressiveFloatingToolbarBehavior.scrollDistanceThreshold,
    this.collapseThreshold =
        ExpressiveFloatingToolbarBehavior.scrollDistanceThreshold,
    super.key,
  });

  /// Builds the page and the toolbar.
  final Widget Function(BuildContext context, bool expanded, Widget child)
  builder;

  /// What scrolls.
  final Widget child;

  /// Whether the toolbar is open at first.
  final bool initiallyExpanded;

  /// How far the page scrolls up before the toolbar opens.
  final double expandThreshold;

  /// How far the page scrolls down before the toolbar closes.
  final double collapseThreshold;

  @override
  State<ExpressiveToolbarScrollExpansion> createState() =>
      _ExpressiveToolbarScrollExpansionState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<bool>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: true,
        ),
      )
      ..add(
        DoubleProperty(
          'expandThreshold',
          expandThreshold,
          defaultValue:
              ExpressiveFloatingToolbarBehavior.scrollDistanceThreshold,
        ),
      )
      ..add(
        DoubleProperty(
          'collapseThreshold',
          collapseThreshold,
          defaultValue:
              ExpressiveFloatingToolbarBehavior.scrollDistanceThreshold,
        ),
      );
  }
}

class _ExpressiveToolbarScrollExpansionState
    extends State<ExpressiveToolbarScrollExpansion> {
  late bool _expanded = widget.initiallyExpanded;
  double _contentOffset = 0;
  late double _threshold = _expanded
      ? -widget.collapseThreshold
      : widget.expandThreshold;

  bool _onScroll(ScrollUpdateNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    // Compose's scroll delta: negative while the content advances.
    final delta = -_advanced(n);
    if (delta == 0) return false;
    _contentOffset += delta;
    if (delta < 0 && _contentOffset <= _threshold) {
      _threshold = _contentOffset + widget.expandThreshold;
      if (_expanded) setState(() => _expanded = false);
    } else if (delta > 0 && _contentOffset >= _threshold) {
      _threshold = _contentOffset - widget.collapseThreshold;
      if (!_expanded) setState(() => _expanded = true);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    _expanded,
    NotificationListener<ScrollUpdateNotification>(
      onNotification: _onScroll,
      child: widget.child,
    ),
  );
}
