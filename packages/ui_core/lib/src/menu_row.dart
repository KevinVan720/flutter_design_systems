/// A row of a menu that a design system builds itself: the pointer and the arrow
/// keys have one place in it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart';
import 'internal/surface_focus.dart';
import 'menubar.dart';
import 'pressable.dart';

/// A row of a menu: a [RawButton] whose highlight is the pointer's and the arrow
/// keys' in one.
///
/// Put rows of it in a [RawPopover] with `arrowKeyNavigation` for a menu of
/// actions that is painted as the design system likes. The keyboard focus goes to
/// the row a pointer moves over, and the arrow keys go on from there, so one row
/// at most is highlighted: [WidgetState.hovered] when the pointer moved last,
/// [WidgetState.focused] when a key moved last. None is highlighted once the
/// pointer has left the menu, nor in a menu opened with a press until the pointer
/// or a key goes to a row.
///
/// ```dart
/// RawPopover(
///   arrowKeyNavigation: true,
///   anchorBuilder: (context, anchor) => RawButton(
///     onPressed: anchor.toggle,
///     builder: (context, states, _) => const Text('More'),
///   ),
///   overlayBuilder: (context, info) => RawMenuRow(
///     onPressed: () => info.closeFor(RawOpenChangeReason.itemPress),
///     semanticLabel: 'Rename',
///     builder: (context, states) => const Text('Rename'),
///   ),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawMenuRow extends StatefulWidget {
  /// A row that [onPressed] presses; null disables it.
  const RawMenuRow({
    super.key,
    required this.onPressed,
    this.semanticLabel,
    required this.builder,
    this.focusNode,
    this.semanticHint,
    this.checked,
    this.selected = false,
    this.expanded,
    this.highlightFollowsPointer = true,
    this.onPointerOver,
    this.mouseCursor,
    this.autofocus = false,
    this.semanticSelected,
  });

  /// Whether it takes the focus as it mounts, in a menu that opens on its chosen
  /// row.
  final bool autofocus;

  /// A screen reader's selected flag, for a row that is a choice; null
  /// leaves it out.
  final bool? semanticSelected;

  /// The cursor over it; null: [RawButton]'s.
  final MouseCursor? mouseCursor;

  /// The row's focus; null: its own.
  final FocusNode? focusNode;

  /// Presses it; null disables it.
  final VoidCallback? onPressed;

  /// What a screen reader calls it, in place of the text inside it. Null: that
  /// text.
  final String? semanticLabel;

  /// What a screen reader adds (its shortcut).
  final String? semanticHint;

  /// Its check, for a row that toggles.
  final bool? checked;

  /// Whether it is painted [WidgetState.selected]: the chosen row of several, or
  /// one whose submenu is open.
  final bool selected;

  /// Whether its submenu is open, for a row that opens one.
  final bool? expanded;

  /// Whether a pointer over it moves the keyboard focus here, as
  /// [RawMenuBar.highlightFollowsPointer]; false: its states are its own.
  final bool highlightFollowsPointer;

  /// Told as a pointer comes over it (a submenu's row opens its menu).
  final VoidCallback? onPointerOver;

  /// Paints it for its states.
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;

  @override
  State<RawMenuRow> createState() => _RawMenuRowState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, Set<WidgetState> states)
        >.has('builder', builder),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticHint', semanticHint, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('checked', checked, defaultValue: null))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(
        FlagProperty(
          'highlightFollowsPointer',
          value: highlightFollowsPointer,
          ifFalse: 'highlightFollowsPointer: false',
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has('onPointerOver', onPointerOver),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<bool>(
          'semanticSelected',
          semanticSelected,
          defaultValue: null,
        ),
      );
  }
}

class _RawMenuRowState extends State<RawMenuRow> {
  FocusNode? _own;

  FocusNode get _node =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'menu row'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  // The pointer over the row: the keys come here, or, on a disabled row,
  // go to the surface (none lit).
  void _over(RawSurfaceFocus shared) {
    if (widget.onPressed == null || !_node.canRequestFocus) {
      shared.focusSurface();
    } else if (!_node.hasPrimaryFocus) {
      _node.requestFocus();
    }
  }

  // The pointer left the row: none lit, unless the keys moved last (or the
  // next row takes it, in the same dispatch).
  void _left(RawSurfaceFocus shared) {
    if (!mounted || !shared.byPointer.value || !_node.hasPrimaryFocus) return;
    shared.focusSurface();
  }

  @override
  Widget build(BuildContext context) {
    final shared = widget.highlightFollowsPointer
        ? RawSurfaceFocus.maybeOf(context)
        : null;
    final node = _node;
    Widget row = RawButton(
      focusNode: node,
      onPressed: widget.onPressed,
      mouseCursor: widget.mouseCursor,
      checked: widget.checked,
      selected: widget.selected,
      semanticSelected: widget.semanticSelected,
      autofocus: widget.autofocus,
      expanded: widget.expanded,
      semanticLabel: widget.semanticLabel,
      semanticHint: widget.semanticHint,
      excludeSemantics: widget.semanticLabel != null,
      // A finger's press takes the place, as a mouse's hover has.
      onStatesChanged: shared == null
          ? null
          : (states) {
              if (states.contains(WidgetState.pressed)) _over(shared);
            },
      builder: (context, states, _) {
        if (shared == null) return widget.builder(context, states);
        return ListenableBuilder(
          listenable: Listenable.merge([shared.byPointer, node]),
          builder: (context, _) => widget.builder(
            context,
            rawMenuRowStates(
              states,
              current: node.hasPrimaryFocus,
              byPointer: shared.byPointer.value,
            ),
          ),
        );
      },
    );
    final onPointerOver = widget.onPointerOver;
    if (shared != null || onPointerOver != null) {
      row = MouseRegion(
        onEnter: (_) {
          if (shared != null) _over(shared);
          onPointerOver?.call();
        },
        // Not a finger's hover: the web sends one as a finger lifts, and no
        // exit follows it.
        onHover: shared == null
            ? null
            : (event) {
                if (event.kind != PointerDeviceKind.touch) _over(shared);
              },
        onExit: shared == null ? null : (_) => _left(shared),
        child: row,
      );
    }
    return row;
  }
}
