import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// A small choice or a filter: grey while it is off, lit from below with a
/// tick while it is on.
///
/// ```dart
/// AuroraChip(
///   label: const Text('Billable'),
///   selected: billable,
///   onSelected: (on) => setState(() => billable = on),
/// )
/// ```
///
/// With [onPressed] it acts, and with [onDeleted] it has a cross that takes it
/// away.
///
/// {@category Inputs}
class AuroraChip extends StatelessWidget {
  /// A chip that says [label].
  const AuroraChip({
    super.key,
    required this.label,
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

  /// Its words.
  final Widget label;

  /// Whether it is on.
  final bool selected;

  /// Called with the value a press asks for. Without it and [onPressed] the
  /// chip only says something.
  final ValueChanged<bool>? onSelected;

  /// Called on a press, for a chip that acts.
  final VoidCallback? onPressed;

  /// Called by the cross at its end; without it there is no cross.
  final VoidCallback? onDeleted;

  /// What a screen reader says for the cross; the localized "Delete" and the
  /// chip's words when null.
  final String? deleteLabel;

  /// An icon before the words while it is off; the tick takes its place.
  final Widget? icon;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [AuroraThemeData.chipStyle]: the light, the face, the
  /// words, the icon, the corner, the padding, the least size and the cursor.
  final AuroraStyle? style;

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

  List<AuroraStyle?> _layers(BuildContext context) => [
    style,
    AuroraTheme.of(context).chipStyle,
  ];

  Widget _chip(BuildContext context, Widget? room) {
    final change = onSelected;
    final press =
        onPressed ?? (change == null ? null : () => change(!selected));
    if (press == null && enabled) {
      return MergeSemantics(
        child: _words(context, {if (selected) WidgetState.selected}, room),
      );
    }
    return RawButton(
      onPressed: enabled ? press : null,
      selected: selected,
      semanticSelected: change == null ? null : selected,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: AuroraPart.cursor(_layers(context), enabled: enabled),
      builder: (context, states, _) =>
          AuroraPressable(child: _words(context, states, room)),
    );
  }

  Widget _words(BuildContext context, Set<WidgetState> states, Widget? room) {
    final part = AuroraPart(context, _layers(context), states);
    final c = part.colors;
    final ink = part.ink(selected ? c.ink : c.inkMuted);
    final least = part.look.minimumSize;
    final glyph = selected
        ? const AuroraIcon(AuroraIcons.check, size: 14, weight: 2.2)
        : icon;
    return part.surface(
      _face(part),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? part.height - 6,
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
            child: auroraWords(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (glyph != null) ...[glyph, const SizedBox(width: 6)],
                  Flexible(child: label),
                  ?room,
                ],
              ),
              style: part.text(part.theme.textTheme.label, ink),
              icon: part.iconInk(ink),
              iconSize: 15,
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
    return RawButton(
      onPressed: enabled ? onDeleted : null,
      semanticLabel: deleteLabel ?? [delete, ?words].join(' '),
      builder: (context, states, _) {
        final part = AuroraPart(context, [
          for (final layer in _layers(context)) auroraItemStyle(layer),
        ], states);
        final c = part.colors;
        return AuroraPressable(
          minSize: Size.square(part.isTouch ? 44 : 24),
          child: part.surface(
            AuroraFace(
              fill: part.isPlain && part.isPressed ? c.chosen : part.raisedOver,
              radius: 12,
              opacity: part.isOver ? 1 : 0,
              line: part.isFocused ? 1 : 0,
            ),
            child: SizedBox.square(
              dimension: 24,
              child: Center(
                child: AuroraIcon(
                  AuroraIcons.close,
                  size: 13,
                  color: part.iconInk(part.isOver ? c.ink : c.inkMuted),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  AuroraFace _face(AuroraPart part) {
    final c = part.colors;
    const radius = 16.0;
    if (!selected) {
      return AuroraFace(
        fill: auroraRaised(part),
        hairline: auroraRaisedEdge(part),
        radius: radius,
      );
    }
    if (part.isPlain) {
      return AuroraFace(
        fill: part.isOver ? c.chosenOver : c.chosen,
        hairline: 0.14,
        radius: radius,
      );
    }
    return AuroraFace(
      fill: c.lit,
      hairline: 0.14,
      radius: radius,
      flare: const AuroraFlare(strength: 0.8, width: 0.72, height: 15),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
