import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/button_face.dart';
import '../../parts/button_stretch.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

enum _Kind { primary, secondary, start }

/// A button. The unnamed constructor is the main action of a page,
/// [CivicButton.secondary] another action, and [CivicButton.start] starts a
/// service.
///
/// In a window below 600 wide it fills the width; [expand] changes that.
///
/// While its action runs, set [busy]: it then shows a spinner and can't be
/// pressed.
///
/// ```dart
/// CivicButton(
///   onPressed: () => Navigator.of(context).pushNamed('/check'),
///   child: const Text('Continue'),
/// )
/// ```
class CivicButton extends StatelessWidget {
  /// The main action of a page.
  const CivicButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.isDestructiveAction = false,
    this.icon,
    this.expand,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.busy = false,
    this.busyLabel,
  }) : _kind = _Kind.primary;

  /// The main action of a page, with a text as its label.
  CivicButton.label(
    String label, {
    super.key,
    required this.onPressed,
    this.isDestructiveAction = false,
    this.icon,
    this.expand,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.busy = false,
    this.busyLabel,
  }) : child = Text(label),
       _kind = _Kind.primary;

  /// Another action, such as "Save and come back later".
  const CivicButton.secondary({
    super.key,
    required this.onPressed,
    required this.child,
    this.isDestructiveAction = false,
    this.icon,
    this.expand,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.busy = false,
    this.busyLabel,
  }) : _kind = _Kind.secondary;

  /// A larger button with an arrow that starts a service, such as "Start now".
  const CivicButton.start({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon = const CivicGlyph(RawGlyph.forward),
    this.expand,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.busy = false,
    this.busyLabel,
  }) : isDestructiveAction = false,
       _kind = _Kind.start;

  final _Kind _kind;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The label.
  final Widget child;

  /// Whether the action is destructive, such as deleting. The button is then
  /// red.
  final bool isDestructiveAction;

  /// An icon after the label.
  final Widget? icon;

  /// Whether it fills the available width; when null, only in a window below
  /// 600 wide.
  final bool? expand;

  /// Its style, over the theme's for its kind, such as
  /// [CivicThemeData.primaryButtonStyle].
  ///
  /// Doesn't use `shadows`. Also uses `iconColor`, `alignment`, `mouseCursor`,
  /// `depth` and `tapTargetSize`.
  final CivicStyle? style;

  /// {@template civic.focusNode}
  /// The focus node; null creates one.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template civic.autofocus}
  /// Whether it takes the focus when it first appears.
  /// {@endtemplate}
  final bool autofocus;

  /// {@template civic.statesController}
  /// The states it shows, such as [WidgetState.focused]; null creates a
  /// controller.
  /// {@endtemplate}
  final WidgetStatesController? statesController;

  /// Whether its action is running. It then shows a spinner with [busyLabel]
  /// and can't be pressed.
  final bool busy;

  /// The label while [busy]; "Loading" in the app's language when null.
  final String? busyLabel;

  /// A [CivicStyle] with the same values in every state.
  ///
  /// [edge] is the colour of the edge at the bottom and [depth] its height;
  /// [side] is a border around the button. A value that is null stays as in the
  /// theme.
  ///
  /// ```dart
  /// CivicButton(
  ///   onPressed: save,
  ///   style: CivicButton.styleFrom(fill: const Color(0xFF00703C), depth: 2),
  ///   child: const Text('Save and continue'),
  /// )
  /// ```
  static CivicStyle styleFrom({
    Color? fill,
    Color? foreground,
    Color? iconColor,
    Color? edge,
    BorderSide? side,
    double? depth,
    OutlinedBorder? shape,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    Size? fixedSize,
    Size? maximumSize,
    AlignmentGeometry? alignment,
    TextStyle? textStyle,
    double? iconSize,
    Size? tapTargetSize,
  }) {
    WidgetStateProperty<T?>? all<T>(T? value) =>
        value == null ? null : WidgetStatePropertyAll<T?>(value);
    return CivicStyle(
      backgroundColor: all(fill),
      foregroundColor: all(foreground),
      iconColor: all(iconColor),
      sideColor: all(edge),
      side: all(side),
      depth: all(depth),
      shape: all(shape),
      padding: all(padding),
      minimumSize: all(minimumSize),
      fixedSize: all(fixedSize),
      maximumSize: all(maximumSize),
      alignment: alignment,
      textStyle: all(textStyle),
      iconSize: all(iconSize),
      tapTargetSize: tapTargetSize,
    );
  }

  static void _hold() {}

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.maybeSizeOf(context)?.width ?? 1024;
    final stretch =
        expand ??
        CivicButtonStretch.maybeOf(context) ??
        width < CivicLayout.medium;
    final kind = switch (_kind) {
      _Kind.primary => CivicButtonKind.primary,
      _Kind.secondary => CivicButtonKind.secondary,
      _Kind.start => CivicButtonKind.start,
    };
    final kindStyle = civicButtonKindStyle(
      context.civicTheme,
      kind,
      destructive: isDestructiveAction,
    );
    final cursor = onPressed == null
        ? SystemMouseCursors.basic
        : busy
        ? SystemMouseCursors.progress
        : SystemMouseCursors.click;
    // Spans a bounded column without a LayoutBuilder, so a dialog or a row
    // can still measure the button by its words.
    return _Stretch(
      stretch: stretch,
      child: RawTapTargetPadding(
        minSize: civicTapTarget(
          context,
          RawStyleOf([style, kindStyle], const {}),
        ),
        child: RawButton(
          // Busy, it keeps its focus and its look: it takes the press and
          // does nothing with it.
          onPressed: busy && onPressed != null ? _hold : onPressed,
          focusNode: focusNode,
          autofocus: autofocus,
          statesController: statesController,
          mouseCursor:
              style?.mouseCursor == null && kindStyle?.mouseCursor == null
              ? cursor
              : WidgetStateMouseCursor.resolveWith(
                  (states) =>
                      RawStyleOf([style, kindStyle], states).mouseCursor ??
                      cursor,
                ),
          builder: (context, states, _) => CivicButtonSurface(
            states: states,
            kind: kind,
            destructive: isDestructiveAction,
            icon: icon,
            style: style,
            busy: busy,
            busyLabel: busyLabel,
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<_Kind>('kind', _kind))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('expand', expand, defaultValue: null))
      ..add(DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(StringProperty('busyLabel', busyLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<WidgetStatesController>(
          'statesController',
          statesController,
          defaultValue: null,
        ),
      );
  }
}

/// Makes a button as wide as its space, or keeps its own width.
class _Stretch extends SingleChildRenderObjectWidget {
  const _Stretch({required this.stretch, super.child});

  final bool stretch;

  @override
  _RenderStretch createRenderObject(BuildContext context) =>
      _RenderStretch(stretch, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderStretch renderObject) =>
      renderObject
        ..stretch = stretch
        ..direction = Directionality.of(context);
}

class _RenderStretch extends RenderShiftedBox {
  _RenderStretch(this._stretch, this._direction) : super(null);

  bool _stretch;
  set stretch(bool value) {
    if (value == _stretch) return;
    _stretch = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  BoxConstraints _inner(BoxConstraints constraints) => _stretch
      ? (constraints.hasBoundedWidth
            ? constraints.tighten(width: constraints.maxWidth)
            : constraints)
      : constraints.copyWith(minWidth: 0);

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) => constraints
      .constrain(child?.getDryLayout(_inner(constraints)) ?? Size.zero);

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) => child?.getDryBaseline(_inner(constraints), baseline);

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_inner(constraints), parentUsesSize: true);
    size = constraints.constrain(child.size);
    final spare = size.width - child.size.width;
    (child.parentData! as BoxParentData).offset = Offset(
      _direction == TextDirection.rtl ? spare : 0,
      0,
    );
  }
}
