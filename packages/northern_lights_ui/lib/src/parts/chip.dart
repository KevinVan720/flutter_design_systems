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
/// {@category Inputs}
class AuroraChip extends StatelessWidget {
  /// A chip that says [label].
  const AuroraChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.icon,
    this.enabled = true,
    this.focusNode,
    this.statesController,
    this.style,
  });

  /// Its words.
  final Widget label;

  /// Whether it is on.
  final bool selected;

  /// Called with the value a press asks for; null for a chip that only says
  /// something.
  final ValueChanged<bool>? onSelected;

  /// An icon before the words while it is off; the tick takes its place.
  final Widget? icon;

  /// Whether it can be used.
  final bool enabled;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [AuroraThemeData.chipStyle]: the light, the face, the
  /// words, the icon, the corner, the padding, the least size and the cursor.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    final layers = [style, theme.chipStyle];
    final change = onSelected;
    return RawButton(
      onPressed: change == null || !enabled ? null : () => change(!selected),
      selected: selected,
      semanticSelected: change == null ? null : selected,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: AuroraPart.cursor(
        layers,
        enabled: enabled && change != null,
      ),
      builder: (context, given, _) {
        // A chip that only says something is not off.
        final states = {
          for (final state in given)
            if (state != WidgetState.disabled || !enabled) state,
          if (!enabled) WidgetState.disabled,
        };
        final part = AuroraPart(context, layers, states);
        final c = part.colors;
        final ink = part.ink(selected ? c.ink : c.inkMuted);
        final least = part.look.minimumSize;
        final glyph = selected
            ? const AuroraIcon(AuroraIcons.check, size: 14, weight: 2.2)
            : icon;
        return AuroraPressable(
          child: part.surface(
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
                    14,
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
                      ],
                    ),
                    style: part.text(theme.textTheme.label, ink),
                    icon: part.iconInk(ink),
                    iconSize: 15,
                  ),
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
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
