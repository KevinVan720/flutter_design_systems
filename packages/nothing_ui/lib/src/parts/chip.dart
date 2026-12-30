import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A small choice or filter that can be on or off. With [onPressed] it is a
/// button, and with [onDeleted] it can be removed.
///
/// ```dart
/// NothingChip(
///   label: const Text('Billable'),
///   selected: billable,
///   onSelected: (on) => setState(() => billable = on),
/// )
/// ```
///
/// {@category Inputs}
class NothingChip extends StatelessWidget {
  /// A chip that says [label].
  const NothingChip({
    super.key,
    required this.label,
    this.count,
    this.selected = false,
    this.onSelected,
    this.onPressed,
    this.onDeleted,
    this.deleteLabel,
    this.icon,
    this.enabled = true,
    this.focusNode,
    this.statesController,
    this.style,
  }) : assert(
         onSelected == null || onPressed == null,
         'a press chooses the chip or acts, not both',
       );

  /// The label.
  final Widget label;

  /// How many it finds, after its label.
  final String? count;

  /// Whether it is on.
  final bool selected;

  /// Called with the new value. Without it and [onPressed] the chip is only a
  /// label.
  final ValueChanged<bool>? onSelected;

  /// Called when pressed, for a chip that is a button.
  final VoidCallback? onPressed;

  /// Called by its remove button; null shows none.
  final VoidCallback? onDeleted;

  /// The name of the remove button for a screen reader; null is "Delete" in the
  /// app's language with the label.
  final String? deleteLabel;

  /// The icon before the label.
  final Widget? icon;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [NothingThemeData.chipStyle]: the background, the outline,
  /// the text, the icon, the corners, the space inside, the smallest size and
  /// the mouse cursor.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    if (onDeleted == null) return _chip(context, null);
    return IntrinsicWidth(
      child: RawListRow(
        control: _cross(context),
        builder: (context, room) =>
            _chip(context, SizedBox(width: 28, height: 0, child: room)),
      ),
    );
  }

  List<NothingStyle?> _layers(BuildContext context) => [
    style,
    NothingTheme.of(context).chipStyle,
  ];

  Widget _chip(BuildContext context, Widget? room) {
    final change = onSelected;
    final press =
        onPressed ?? (change == null ? null : () => change(!selected));
    if (press == null && enabled) {
      return MergeSemantics(
        child: _face(context, {if (selected) WidgetState.selected}, room),
      );
    }
    return RawButton(
      onPressed: enabled ? press : null,
      selected: selected,
      semanticSelected: change == null ? null : selected,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: NothingPart.cursor(_layers(context), enabled: enabled),
      builder: (context, states, _) =>
          NothingPressable(child: _face(context, states, room)),
    );
  }

  Widget _face(BuildContext context, Set<WidgetState> states, Widget? room) {
    final part = NothingPart(context, _layers(context), states);
    final c = part.colors;
    final least = part.look.minimumSize;
    final glyph = icon;
    return part.surface(
      NothingFace(
        fill: selected ? part.overSolid(c.main) : part.veil,
        line: selected ? null : c.rim,
        radius: part.corners.control,
      ),
      shrink: 0.9,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? part.chipHeight,
        ),
        child: Padding(
          padding: part.padding(
            EdgeInsetsDirectional.fromSTEB(
              glyph == null ? 14 : 11,
              6,
              room == null ? 14 : 4,
              6,
            ),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: NothingTurn(
              part: part,
              on: selected,
              builder: (context, part, on) {
                final ink = part.ink(on ? c.onMain : c.ink, solid: on);
                return nothingWords(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (glyph != null) ...[glyph, const SizedBox(width: 6)],
                      Flexible(child: label),
                      if (count case final number?)
                        Transform.translate(
                          offset: const Offset(0, -3),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(start: 3),
                            child: Opacity(
                              opacity: 0.75,
                              child: Text(
                                number,
                                style: const TextStyle(fontSize: 10),
                              ),
                            ),
                          ),
                        ),
                      ?room,
                    ],
                  ),
                  style: part.text(part.type.label, ink),
                  icon: part.iconInk(ink, solid: true),
                  iconSize: part.look.iconSize ?? 18,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _cross(BuildContext context) {
    final words = switch (label) {
      Text(:final data?) => data,
      Text(:final textSpan?) => textSpan.toPlainText(),
      _ => null,
    };
    final delete = RawWidgetsLocalizations.of(context).deleteButtonTooltip;
    return NothingTurn(
      part: NothingPart(context, _layers(context), {
        if (selected) WidgetState.selected,
      }),
      on: selected,
      builder: (context, part, on) => NothingOnFill(
        fill: on ? part.colors.main : null,
        ink: on ? part.colors.onMain : part.colors.ink,
        child: RawButton(
          onPressed: enabled ? onDeleted : null,
          semanticLabel: deleteLabel ?? [delete, ?words].join(' '),
          builder: (context, states, _) {
            final part = NothingPart(context, [
              for (final layer in _layers(context)) nothingItemStyle(layer),
            ], states);
            return NothingPressable(
              minSize: Size.square(
                RawTapTargets.of(context).inputOn() == RawInput.touch ? 44 : 24,
              ),
              child: part.surface(
                NothingFace(fill: part.veil, radius: part.corners.control),
                child: SizedBox.square(
                  dimension: 24,
                  child: Center(
                    child: NothingIcon(
                      NothingIcons.close,
                      size: 16,
                      color: part.iconInk(
                        part.isOver ? part.colors.ink : part.colors.inkMuted,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has('onSelected', onSelected),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDeleted', onDeleted))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
