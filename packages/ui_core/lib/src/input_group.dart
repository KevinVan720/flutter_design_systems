/// [RawInputGroup], a frame round a text field with icons and buttons, and
/// [RawPasswordReveal], for a password that can be shown.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'form_field.dart' show RawInputDecorator;
import 'internal/text_field_scope.dart';
import 'localizations.dart';

/// Builds the frame round [child] for its [states]: focused when anything in it
/// has the focus, hovered, disabled, and error.
///
/// {@category Forms & fields}
typedef RawInputGroupBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
  Widget child,
);

/// One frame round a text field and what stands beside it, such as an icon or a
/// button. A press on the frame focuses the field.
///
/// ```dart
/// RawInputGroup(
///   focusNode: focusNode,
///   builder: (context, states, child) => child,
///   child: const Text('kg'),
/// )
/// ```
///
/// {@category Forms & fields}
class RawInputGroup extends StatefulWidget {
  /// A frame round [child], which holds the text field with [focusNode].
  const RawInputGroup({
    super.key,
    required this.focusNode,
    required this.builder,
    required this.child,
    this.enabled = true,
    this.isError = false,
    this.mouseCursor = SystemMouseCursors.text,
  });

  /// The focus node of the text field, which you dispose.
  final FocusNode focusNode;

  /// Builds the frame.
  final RawInputGroupBuilder builder;

  /// The text field and what stands beside it, in your own layout.
  final Widget child;

  /// Whether it can be used. When false, nothing in it can be focused, but you
  /// still have to disable the text field and the buttons.
  final bool enabled;

  /// Whether it shows an error. A [RawInputDecorator] round it with an error
  /// turns this on too.
  final bool isError;

  /// The mouse cursor over the frame.
  final MouseCursor mouseCursor;

  @override
  State<RawInputGroup> createState() => _RawInputGroupState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<FocusNode>('focusNode', focusNode))
      ..add(ObjectFlagProperty<RawInputGroupBuilder>.has('builder', builder))
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'enabled: false',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'isError',
          value: isError,
          ifTrue: 'isError',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: SystemMouseCursors.text,
        ),
      );
  }
}

class _RawInputGroupState extends State<RawInputGroup> {
  bool _focused = false;
  bool _hovered = false;

  @override
  void didUpdateWidget(RawInputGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && widget.focusNode.hasFocus) {
      widget.focusNode.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final states = <WidgetState>{
      if (_focused && widget.enabled) WidgetState.focused,
      if (_hovered && widget.enabled) WidgetState.hovered,
      if (!widget.enabled) WidgetState.disabled,
      if (widget.isError || RawInputDecorator.isErrorOf(context))
        WidgetState.error,
    };
    Widget group = widget.builder(context, states, widget.child);
    group = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: group,
    );
    // A tap the add-ons do not take (their own buttons win the arena) puts
    // the caret in the field. In a text field's builder the field takes it,
    // placing the caret where the tap is, as a tap on the text does.
    if (!TextFieldDecorationScope.isIn(context)) {
      group = GestureDetector(
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        onTap: widget.enabled ? widget.focusNode.requestFocus : null,
        child: group,
      );
    }
    group = MouseRegion(
      cursor: widget.enabled ? widget.mouseCursor : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: group,
    );
    if (!widget.enabled) group = ExcludeFocus(child: group);
    return group;
  }
}

/// Holds whether a password is hidden. You create it and dispose it.
///
/// ```dart
/// RawPasswordController(obscured: false)
/// ```
///
/// {@category Forms & fields}
class RawPasswordController extends ValueNotifier<bool> {
  /// A controller for a password that is hidden at first, unless [obscured] is
  /// false.
  RawPasswordController({bool obscured = true}) : super(obscured);

  /// Whether the password is hidden.
  bool get obscured => value;

  /// Shows the password, or hides it.
  void toggle() => value = !value;
}

/// What a [RawPasswordReveal]'s builder gets to draw the field and its button.
///
/// {@category Forms & fields}
@immutable
class RawPasswordDetails {
  /// Made by the [RawPasswordReveal].
  const RawPasswordDetails({
    required this.obscured,
    required this.toggle,
    required this.toggleLabel,
  });

  /// Whether the password is hidden, for the `obscureText` of the field.
  final bool obscured;

  /// Shows or hides the password, for the `onPressed` of the button.
  final VoidCallback toggle;

  /// The name of the button for a screen reader, "Show password" or "Hide
  /// password". Also give the button `semanticSelected: !obscured`.
  final String toggleLabel;
}

/// Lets the user show and hide a password with a button. Your [builder] builds
/// the text field and the button.
///
/// ```dart
/// RawPasswordReveal(
///   builder: (context, password) => Text(password.toggleLabel),
/// )
/// ```
///
/// {@category Forms & fields}
class RawPasswordReveal extends StatefulWidget {
  /// A password field with a button that shows the password.
  const RawPasswordReveal({
    super.key,
    required this.builder,
    this.controller,
    this.focusNode,
    this.hideOnBlur = false,
    this.showLabel,
    this.hideLabel,
  });

  /// Builds the text field with its button.
  final Widget Function(BuildContext context, RawPasswordDetails password)
  builder;

  /// The controller, which you dispose; null creates one.
  final RawPasswordController? controller;

  /// The focus node of the text field, which you dispose. Needed for
  /// [hideOnBlur], and to keep the focus in the field when the button is
  /// pressed.
  final FocusNode? focusNode;

  /// Whether the password is hidden again when the field loses the focus. Needs
  /// a [focusNode].
  final bool hideOnBlur;

  /// The name of the button while the password is hidden; null uses
  /// [RawWidgetsLocalizations.showPasswordLabel].
  final String? showLabel;

  /// The name of the button while the password shows; null uses
  /// [RawWidgetsLocalizations.hidePasswordLabel].
  final String? hideLabel;

  @override
  State<RawPasswordReveal> createState() => _RawPasswordRevealState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, RawPasswordDetails password)
        >.has('builder', builder),
      )
      ..add(
        DiagnosticsProperty<RawPasswordController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'hideOnBlur',
          value: hideOnBlur,
          ifTrue: 'hideOnBlur',
          defaultValue: false,
        ),
      )
      ..add(StringProperty('showLabel', showLabel, defaultValue: null))
      ..add(StringProperty('hideLabel', hideLabel, defaultValue: null));
  }
}

class _RawPasswordRevealState extends State<RawPasswordReveal> {
  RawPasswordController? _own;

  RawPasswordController get _controller =>
      widget.controller ?? (_own ??= RawPasswordController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
    widget.focusNode?.addListener(_focusChanged);
  }

  @override
  void didUpdateWidget(RawPasswordReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _own)?.removeListener(_changed);
      _controller.addListener(_changed);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode?.removeListener(_focusChanged);
      widget.focusNode?.addListener(_focusChanged);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_changed);
    widget.focusNode?.removeListener(_focusChanged);
    _own?.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  void _focusChanged() {
    final node = widget.focusNode!;
    if (widget.hideOnBlur && !node.hasFocus && !_controller.obscured) {
      _controller.value = true;
    }
  }

  void _toggle() {
    final node = widget.focusNode;
    final had = node?.hasFocus ?? false;
    _controller.toggle();
    if (had && !node!.hasFocus) node.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final obscured = _controller.obscured;
    return widget.builder(
      context,
      RawPasswordDetails(
        obscured: obscured,
        toggle: _toggle,
        toggleLabel: obscured
            ? widget.showLabel ??
                  RawWidgetsLocalizations.of(context).showPasswordLabel
            : widget.hideLabel ??
                  RawWidgetsLocalizations.of(context).hidePasswordLabel,
      ),
    );
  }
}
