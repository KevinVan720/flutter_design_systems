/// A segmented button: a row of options of which the user selects one or
/// several.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/widgets.dart';

import 'form_field.dart' show RawInputDecorator;
import 'pressable.dart';
import 'roving_focus.dart';

/// Builds an option for its [states]: selected, focused (by the keyboard),
/// hovered, pressed, disabled or error.
///
/// {@category Controls}
typedef RawSegmentBuilder<T> = Widget Function(
  BuildContext context,
  T value,
  Set<WidgetState> states,
);

/// A row or column of [options] of which the user selects one, or several with
/// [multiSelectionEnabled].
///
/// Draw each option in [itemBuilder]. Tab reaches the row once, and the arrow
/// keys move between the options. When only one can be selected, the arrow keys
/// also select it.
///
/// ```dart
/// RawSegmentedButton<String>(
///   options: const ['day', 'week'],
///   selected: const {'day'},
///   onSelectionChanged: (next) {},
///   itemBuilder: (context, value, states) => Text(value),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Controls}
class RawSegmentedButton<T> extends StatefulWidget {
  /// A row of [options], with those in [selected] selected.
  const RawSegmentedButton({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelectionChanged,
    required this.itemBuilder,
    this.multiSelectionEnabled = false,
    this.emptySelectionAllowed = false,
    this.isEnabled,
    this.labelOf,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.layoutBuilder,
    this.minimumSize = const Size(40, 40),
    this.mouseCursor,
  });

  /// The options, in order.
  final List<T> options;

  /// The selected options.
  final Set<T> selected;

  /// Called with the new selection.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// The mouse cursor over an option; a [WidgetStateMouseCursor] can differ by
  /// state. Null uses the click cursor over options that can be selected.
  final MouseCursor? mouseCursor;

  /// Builds an option.
  final RawSegmentBuilder<T> itemBuilder;

  /// Whether several options can be selected.
  final bool multiSelectionEnabled;

  /// Whether pressing the selected option again leaves none selected. With
  /// [multiSelectionEnabled] that is always possible.
  final bool emptySelectionAllowed;

  /// Whether an option can be selected; null allows all.
  final bool Function(T value)? isEnabled;

  /// The name of an option for a screen reader; null uses the text in it.
  final String Function(T value)? labelOf;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The direction of the options.
  final Axis direction;

  /// Lays out the options; null puts them in a row or column at their own size.
  ///
  /// What [itemBuilder] builds is centred in the space of its option. For
  /// options that share the width, put each in an [Expanded] and let what you
  /// build fill its space, such as with [SizedBox.expand]:
  ///
  /// ```dart
  /// RawSegmentedButton<String>(
  ///   options: const ['day', 'week', 'month'],
  ///   selected: const {'week'},
  ///   onSelectionChanged: (next) {},
  ///   layoutBuilder: (context, items) =>
  ///       Row(children: [for (final item in items) Expanded(child: item)]),
  ///   itemBuilder: (context, value, states) => SizedBox(
  ///     width: double.infinity,
  ///     child: Text(value, textAlign: TextAlign.center),
  ///   ),
  /// )
  /// ```
  final Widget Function(BuildContext context, List<Widget> items)?
  layoutBuilder;

  /// The smallest size of an option's tap target.
  final Size minimumSize;

  @override
  State<RawSegmentedButton<T>> createState() => _RawToggleGroupState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(IterableProperty<T>('selected', selected))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onSelectionChanged',
          onSelectionChanged,
        ),
      )
      ..add(
        ObjectFlagProperty<RawSegmentBuilder<T>>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(
        FlagProperty(
          'multiSelectionEnabled',
          value: multiSelectionEnabled,
          ifTrue: 'multiSelectionEnabled',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'emptySelectionAllowed',
          value: emptySelectionAllowed,
          ifTrue: 'emptySelectionAllowed',
          defaultValue: false,
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function(T value)>.has('isEnabled', isEnabled),
      )
      ..add(
        ObjectFlagProperty<String Function(T value)>.has('labelOf', labelOf),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<Axis>(
          'direction',
          direction,
          defaultValue: Axis.horizontal,
        ),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, List<Widget> items)
        >.has('layoutBuilder', layoutBuilder),
      )
      ..add(
        DiagnosticsProperty<Size>(
          'minimumSize',
          minimumSize,
          defaultValue: const Size(40, 40),
        ),
      );
  }
}

class _RawToggleGroupState<T> extends State<RawSegmentedButton<T>> {
  final List<FocusNode> _nodes = [];

  bool _enabled(int i) =>
      widget.onSelectionChanged != null &&
      (widget.isEnabled?.call(widget.options[i]) ?? true);

  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _press(int i) {
    final v = widget.options[i];
    final on = widget.selected.contains(v);
    final Set<T> next;
    if (widget.multiSelectionEnabled) {
      next = on ? ({...widget.selected}..remove(v)) : {...widget.selected, v};
    } else if (on) {
      if (!widget.emptySelectionAllowed) return;
      next = {};
    } else {
      next = {v};
    }
    widget.onSelectionChanged?.call(next);
  }

  // One choice is a radio group: a key that moves to an item chooses it.
  void _movedTo(int i) {
    final v = widget.options[i];
    if (!widget.selected.contains(v)) widget.onSelectionChanged?.call({v});
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.options.length;
    while (_nodes.length < n) {
      _nodes.add(FocusNode(debugLabel: 'RawSegmentedButton ${_nodes.length}'));
    }
    while (_nodes.length > n) {
      _nodes.removeLast().dispose();
    }
    final single = !widget.multiSelectionEnabled;
    final items = <Widget>[for (var i = 0; i < n; i++) _item(context, i)];
    final layout =
        widget.layoutBuilder?.call(context, items) ??
        Flex(
          direction: widget.direction,
          mainAxisSize: MainAxisSize.min,
          children: items,
        );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: single ? SemanticsRole.radioGroup : null,
      label: widget.semanticLabel,
      child: RawRovingFocusGroup(
        // One choice answers every arrow, as a radio group does; many, the
        // arrows along the group, as a toolbar's toggles do.
        orientation: single ? null : widget.direction,
        child: layout,
      ),
    );
  }

  Widget _item(BuildContext context, int i) {
    final v = widget.options[i];
    final on = widget.selected.contains(v);
    return RawRovingFocusItem(
      focusNode: _nodes[i],
      enabled: _enabled(i),
      selected: on,
      order: i,
      onMovedTo: widget.multiSelectionEnabled ? null : () => _movedTo(i),
      child: RawButton(
        focusNode: _nodes[i],
        onPressed: _enabled(i) ? () => _press(i) : null,
        selected: on,
        minimumSize: widget.minimumSize,
        mouseCursor: widget.mouseCursor,
        semanticLabel: widget.labelOf?.call(v),
        excludeSemantics: widget.labelOf != null,
        // One choice: radios. Many: toggle buttons, each a button that is
        // selected or not, as SegmentedButton's segments and
        // IconButton(isSelected:) are.
        role: widget.multiSelectionEnabled
            ? RawButtonRole.button
            : RawButtonRole.radio,
        checked: widget.multiSelectionEnabled ? null : on,
        semanticSelected: widget.multiSelectionEnabled ? on : null,
        isError: RawInputDecorator.isErrorOf(context),
        builder: (context, states, _) => widget.itemBuilder(context, v, states),
      ),
    );
  }
}
