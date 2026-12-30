/// Radios that you draw yourself.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Builds a radio for its [states].
typedef CarbonRadioBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
);

/// Radios of which one can be chosen. It is one Tab stop, and the arrow keys
/// choose the next or previous one.
///
/// Each radio in [child] is a [CarbonGroupRadio].
class CarbonGroupRadios<T> extends StatelessWidget {
  /// A group with the radio of [value] chosen.
  const CarbonGroupRadios({
    required this.value,
    required this.onChanged,
    required this.child,
    this.semanticLabel,
    super.key,
  });

  /// The value of the chosen radio; null when there is none.
  final T? value;

  /// Called with the new value; null when the chosen radio is deselected
  /// ([CarbonGroupRadio.toggleable]).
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

/// A radio that [builder] draws. It needs a [CarbonGroupRadios] above it;
/// without one it is disabled.
class CarbonGroupRadio<T> extends StatefulWidget {
  /// A radio for [value].
  const CarbonGroupRadio({
    required this.value,
    required this.enabled,
    required this.label,
    required this.builder,
    this.toggleable = false,
    this.isError = false,
    super.key,
  });

  /// What it stands for.
  final T value;

  /// Whether it can be chosen.
  final bool enabled;

  /// The name for a screen reader.
  final String label;

  /// Draws it.
  final CarbonRadioBuilder builder;

  /// Whether pressing it again deselects it.
  final bool toggleable;

  /// Whether the choice is wrong; [builder] then gets [WidgetState.error].
  final bool isError;

  @override
  State<CarbonGroupRadio<T>> createState() => _CarbonGroupRadioState<T>();
}

class _CarbonGroupRadioState<T> extends State<CarbonGroupRadio<T>> {
  final FocusNode _node = FocusNode();

  // A click while it can be chosen, else the pointer round it.
  static final WidgetStateProperty<MouseCursor> _cursor =
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? SystemMouseCursors.forbidden
            : SystemMouseCursors.click,
      );

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final registry = RadioGroup.maybeOf<T>(context);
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
          validationResult: widget.isError
              ? SemanticsValidationResult.invalid
              : SemanticsValidationResult.none,
          child: ExcludeSemantics(
            child: MetaData(
              behavior: HitTestBehavior.opaque,
              child: widget.builder(context, {
                ...radio.states,
                if (radio.downPosition != null) WidgetState.pressed,
                if (widget.isError) WidgetState.error,
              }),
            ),
          ),
        ),
      ),
    );
  }
}
