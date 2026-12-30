/// One radio button of Flutter's [RadioGroup], in Art Deco's style.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Builds a radio button for its states.
typedef LacquerGroupRadioBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
);

/// A group of [LacquerGroupRadio]s, made with Flutter's [RadioGroup]. It is one
/// Tab stop, and the arrow keys choose.
class LacquerGroupRadios<T> extends StatelessWidget {
  /// A group with the radio of [value] chosen.
  const LacquerGroupRadios({
    required this.value,
    required this.onChanged,
    required this.child,
    this.semanticLabel,
    super.key,
  });

  /// The value of the chosen radio; null when there is none.
  final T? value;

  /// Called with a new choice, or with null when the chosen one is pressed
  /// again and is [LacquerGroupRadio.toggleable].
  final ValueChanged<T?> onChanged;

  /// What holds the radios.
  final Widget child;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => RadioGroup<T>(
    groupValue: value,
    onChanged: (choice) {
      if (choice != value) onChanged(choice);
    },
    child: RawRadioGroupTraversal<T>(
      child: semanticLabel == null
          ? child
          : Semantics(label: semanticLabel, child: child),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T?>('value', value))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// One radio button of a [RadioGroup], which [builder] draws. Without a group
/// above it, it is disabled.
class LacquerGroupRadio<T> extends StatefulWidget {
  /// A radio for [value].
  const LacquerGroupRadio({
    required this.value,
    required this.enabled,
    required this.label,
    required this.builder,
    this.toggleable = false,
    super.key,
  });

  /// What it stands for.
  final T value;

  /// Whether it can be chosen.
  final bool enabled;

  /// The name for a screen reader.
  final String label;

  /// Draws its radio.
  final LacquerGroupRadioBuilder builder;

  /// Whether pressing it again deselects it.
  final bool toggleable;

  @override
  State<LacquerGroupRadio<T>> createState() => _LacquerGroupRadioState<T>();
}

class _LacquerGroupRadioState<T> extends State<LacquerGroupRadio<T>> {
  final FocusNode _node = FocusNode();

  // Focus shows after a key only, never after a touch or a click. Made with
  // the radio, not at its first focus: it hears which input came last from
  // then on, the key that brings the focus too.
  late final RawFocusShown _shown;
  bool _keyboard = false;

  @override
  void initState() {
    super.initState();
    _shown = RawFocusShown((on) => setState(() => _keyboard = on));
    _node.addListener(_moved);
  }

  void _moved() => _shown.onFocusChange(_node.hasFocus);

  // A click while it can be chosen, else the pointer round it.
  static final WidgetStateProperty<MouseCursor> _cursor =
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? MouseCursor.defer
            : SystemMouseCursors.click,
      );

  @override
  void dispose() {
    _node.removeListener(_moved);
    _shown.dispose();
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final registry = RadioGroup.maybeOf<T>(context);
    // In a field in error each radio shows it and is heard as invalid.
    final wrong = RawInputDecorator.isErrorOf(context);
    return MergeSemantics(
      child: RawRadio<T>(
        value: widget.value,
        mouseCursor: _cursor,
        toggleable: widget.toggleable,
        focusNode: _node,
        autofocus: false,
        groupRegistry: registry,
        enabled: widget.enabled && registry != null,
        builder: (context, radio) => Semantics(
          label: widget.label,
          validationResult: wrong
              ? SemanticsValidationResult.invalid
              : SemanticsValidationResult.none,
          child: ExcludeSemantics(
            child: MetaData(
              behavior: HitTestBehavior.opaque,
              child: widget.builder(context, {
                ...radio.states.where((s) => s != WidgetState.focused),
                if (_keyboard) WidgetState.focused,
                if (radio.downPosition != null) WidgetState.pressed,
                if (wrong) WidgetState.error,
              }),
            ),
          ),
        ),
      ),
    );
  }
}
