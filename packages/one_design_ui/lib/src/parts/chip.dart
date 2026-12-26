import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// A small choice or a filter: a pill with a line round it while it is off, in
/// the accent while it is on.
///
/// ```dart
/// OneChip(
///   label: const Text('Billable'),
///   selected: billable,
///   onSelected: (on) => setState(() => billable = on),
/// )
/// ```
///
/// {@category Inputs}
class OneChip extends StatelessWidget {
  /// A chip that says [label].
  const OneChip({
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

  /// An icon before the words.
  final Widget? icon;

  /// Whether it can be used.
  final bool enabled;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [OneThemeData.chipStyle]: the levers, the face, the
  /// words, the icon, the corner, the padding, the least size and the cursor.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    final layers = [style, theme.chipStyle];
    final change = onSelected;
    return RawButton(
      onPressed: change == null || !enabled ? null : () => change(!selected),
      selected: selected,
      semanticSelected: change == null ? null : selected,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: OnePart.cursor(layers, enabled: enabled && change != null),
      builder: (context, given, _) {
        // A chip that only says something is not off.
        final states = {
          for (final state in given)
            if (state != WidgetState.disabled || !enabled) state,
          if (!enabled) WidgetState.disabled,
        };
        final part = OnePart(context, layers, states);
        final c = part.colors;
        final ink = selected
            ? (part.isDisabled
                  ? part.onAccent.withValues(alpha: c.isDark ? 0.4 : 0.85)
                  : part.look.foregroundColor ?? part.onAccent)
            : part.ink(c.ink);
        final least = part.look.minimumSize;
        final glyph = icon;
        return OnePressable(
          child: part.surface(
            selected
                ? oneAccentFace(part)
                : OneFace(
                    fill: c.card.withValues(alpha: 0),
                    radius: 100,
                    edge: part.isDisabled ? c.fade(c.outline) : c.outline,
                    edgeWidth: 1,
                  ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: least?.width ?? 0,
                minHeight: least?.height ?? part.height(32),
              ),
              child: Padding(
                padding: part.padding(
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: OneWords(
                    style: part
                        .text(theme.textTheme.control, ink)
                        .copyWith(color: ink),
                    iconSize: part.look.iconSize ?? 16,
                    child: glyph == null
                        ? label
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              glyph,
                              const SizedBox(width: 6),
                              Flexible(child: label),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
