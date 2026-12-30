import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawFocusShown;

import '../components/pressable/pressable.dart' show Fluent2FocusRing;

/// Gives a control the keyboard focus, [keys] and a focus ring that shows only
/// while the keyboard is used.
class Fluent2KeyFocus extends StatefulWidget {
  /// Gives [child] the focus, [keys] and a focus ring.
  const Fluent2KeyFocus({
    required this.enabled,
    required this.keys,
    required this.radius,
    required this.child,
    this.ringInsets = EdgeInsets.zero,
    this.focusNode,
    this.autofocus = false,
    this.onFocus,
    super.key,
  });

  /// Whether it can have the focus and use the keys.
  final bool enabled;

  /// What each key does.
  final Map<LogicalKeyboardKey, VoidCallback> keys;

  /// The focus ring's corner radius.
  final double radius;

  /// The space between [child]'s edge and the focus ring.
  final EdgeInsets ringInsets;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Called with true when the keyboard focus arrives and with false when it
  /// leaves.
  final ValueChanged<bool>? onFocus;

  /// The control.
  final Widget child;

  @override
  State<Fluent2KeyFocus> createState() => _Fluent2KeyFocusState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('enabled', enabled))
      ..add(
        DiagnosticsProperty<Map<LogicalKeyboardKey, VoidCallback>>(
          'keys',
          keys,
        ),
      )
      ..add(DoubleProperty('radius', radius))
      ..add(DiagnosticsProperty<EdgeInsets>('ringInsets', ringInsets))
      ..add(DiagnosticsProperty<FocusNode>('focusNode', focusNode))
      ..add(DiagnosticsProperty<bool>('autofocus', autofocus))
      ..add(ObjectFlagProperty<ValueChanged<bool>?>.has('onFocus', onFocus));
  }
}

class _Fluent2KeyFocusState extends State<Fluent2KeyFocus> {
  bool _ring = false;
  late final RawFocusShown _shown;

  @override
  void initState() {
    super.initState();
    // Made with the control, not at its first focus: ui_core gives the web
    // page its cursors when a part that shows focus through it is built, and
    // a slider alone on a page showed the arrow until something took focus.
    _shown = RawFocusShown((on) {
      if (mounted && on != _ring) setState(() => _ring = on);
    });
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final at = widget.ringInsets;
    return Focus(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      // Focus says in the control's own node that it takes the focus and
      // whether it holds it, and takes it when a screen reader or the
      // browser's Tab gives it to that node: on the web the browser's focus
      // lands on the node, and without this the slider was two Tab stops,
      // one of them with no focus indicator.
      canRequestFocus: widget.enabled,
      skipTraversal: !widget.enabled,
      onFocusChange: (focused) {
        _shown.onFocusChange(focused);
        widget.onFocus?.call(_shown.value);
      },
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
          return KeyEventResult.ignored;
        }
        final action = widget.keys[event.logicalKey];
        if (!widget.enabled || action == null) return KeyEventResult.ignored;
        action();
        return KeyEventResult.handled;
      },
      child: Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          widget.child,
          if (_ring)
            Positioned(
              left: at.left,
              top: at.top,
              right: at.right,
              bottom: at.bottom,
              child: IgnorePointer(
                child: Fluent2FocusRing(radius: widget.radius),
              ),
            ),
        ],
      ),
    );
  }
}

/// Draws a focus ring around [child] while it is [focused] and the keyboard is
/// used, for a control that has its own focus.
class Fluent2KeyRing extends StatefulWidget {
  /// A focus ring around [child] while [focused].
  const Fluent2KeyRing({
    required this.focused,
    required this.radius,
    required this.child,
    this.ringInsets = EdgeInsets.zero,
    super.key,
  });

  /// Whether the control has the focus.
  final bool focused;

  /// The focus ring's corner radius.
  final double radius;

  /// The space between [child]'s edge and the focus ring.
  final EdgeInsets ringInsets;

  /// The control.
  final Widget child;

  @override
  State<Fluent2KeyRing> createState() => _Fluent2KeyRingState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('focused', focused))
      ..add(DoubleProperty('radius', radius))
      ..add(DiagnosticsProperty<EdgeInsets>('ringInsets', ringInsets));
  }
}

class _Fluent2KeyRingState extends State<Fluent2KeyRing> {
  bool _ring = false;
  late final RawFocusShown _shown = RawFocusShown((on) {
    if (mounted && on != _ring) setState(() => _ring = on);
  });

  @override
  void initState() {
    super.initState();
    _shown.onFocusChange(widget.focused);
    _ring = _shown.value;
  }

  @override
  void didUpdateWidget(Fluent2KeyRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focused != oldWidget.focused) {
      _shown.onFocusChange(widget.focused);
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final at = widget.ringInsets;
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        widget.child,
        if (_ring)
          Positioned(
            left: at.left,
            top: at.top,
            right: at.right,
            bottom: at.bottom,
            child: IgnorePointer(
              child: Fluent2FocusRing(radius: widget.radius),
            ),
          ),
      ],
    );
  }
}
