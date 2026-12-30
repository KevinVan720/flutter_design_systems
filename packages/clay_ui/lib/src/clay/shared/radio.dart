/// A radio button for components that choose one of several options.
library;

import 'package:flutter/widgets.dart';

/// A radio button that [builder] draws, for a component of your own that
/// chooses one of several options. It needs a [RadioGroup] above it.
///
/// ```dart
/// ClayGroupRadio<String>(value: 'week', label: 'Week', builder: (context, states) => Text(states.contains(WidgetState.selected) ? 'Week, chosen' : 'Week'))
/// ```
class ClayGroupRadio<T> extends StatefulWidget {
  /// A radio button for [value].
  const ClayGroupRadio({
    super.key,
    required this.value,
    required this.label,
    required this.builder,
    this.enabled = true,
    this.toggleable = false,
  });

  /// The value it stands for.
  final T value;

  /// The name for a screen reader.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;

  /// Whether a press on the chosen one deselects it.
  final bool toggleable;

  /// Draws the radio button in its states.
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;

  @override
  State<ClayGroupRadio<T>> createState() => _ClayGroupRadioState<T>();
}

class _ClayGroupRadioState<T> extends State<ClayGroupRadio<T>> {
  final FocusNode _node = FocusNode();

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: RawRadio<T>(
      value: widget.value,
      mouseCursor: WidgetStateMouseCursor.clickable,
      toggleable: widget.toggleable,
      focusNode: _node,
      autofocus: false,
      groupRegistry: RadioGroup.maybeOf<T>(context),
      enabled: widget.enabled,
      // Hit all over, between the face's painted parts too: RawRadio takes a
      // press only where its face is hit.
      builder: (context, radio) => Semantics(
        label: widget.label,
        child: ExcludeSemantics(
          child: Listener(
            behavior: HitTestBehavior.opaque,
            child: widget.builder(context, {
              ...radio.states,
              if (radio.downPosition != null) WidgetState.pressed,
            }),
          ),
        ),
      ),
    ),
  );
}
