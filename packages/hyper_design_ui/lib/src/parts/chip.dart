import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// A small choice or filter that can be on or off. With [onPressed] it is a
/// button, and with [onDeleted] it can be removed.
///
/// ```dart
/// HyperChip(
///   label: const Text('Billable'),
///   selected: billable,
///   onSelected: (on) => setState(() => billable = on),
/// )
/// ```
///
/// {@category Inputs}
class HyperChip extends StatelessWidget {
  /// A chip that says [label].
  const HyperChip({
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

  /// The label.
  final Widget label;

  /// Whether it is on.
  final bool selected;

  /// Called with the new value. Without it and [onPressed] the chip is only a
  /// label.
  final ValueChanged<bool>? onSelected;

  /// The icon before the label.
  final Widget? icon;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [HyperThemeData.chipStyle]: the background, the outline,
  /// the text, the icon, the corners, the space inside, the smallest size and
  /// the mouse cursor.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    final layers = [style, theme.chipStyle];
    final change = onSelected;
    return RawButton(
      onPressed: change == null || !enabled ? null : () => change(!selected),
      selected: selected,
      semanticSelected: change == null ? null : selected,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: HyperPart.cursor(layers, enabled: enabled && change != null),
      builder: (context, given, _) {
        // A chip that only says something is not off.
        final states = {
          for (final state in given)
            if (state != WidgetState.disabled || !enabled) state,
          if (!enabled) WidgetState.disabled,
        };
        final part = HyperPart(context, layers, states);
        final c = part.colors;
        final ink = selected
            ? (part.isDisabled
                  ? part.onAccent.withValues(alpha: c.isDark ? 0.35 : 0.85)
                  : part.look.foregroundColor ?? part.onAccent)
            : part.ink(c.inkMuted);
        final least = part.look.minimumSize;
        final glyph = icon;
        return HyperPressable(
          child: part.surface(
            selected
                ? hyperAccentFace(part, radius: 100)
                : HyperFace(
                    fill: switch (part.ground) {
                      HyperGroundKind.page => c.isScene ? c.fill : c.card,
                      HyperGroundKind.card => c.buttonOnCard,
                      HyperGroundKind.sheet => c.fillOnSheet,
                      HyperGroundKind.glass => c.veil,
                    },
                    radius: 100,
                  ),
            wash: selected ? const Color(0xFF000000) : null,
            foreground: ink,
            builder: (context, ink) => ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: least?.width ?? 0,
                minHeight: least?.height ?? part.height(40),
              ),
              child: Padding(
                padding: part.padding(
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: HyperWords(
                    fades: false,
                    // Only the chosen one is firm.
                    style: part
                        .text(
                          selected
                              ? theme.textTheme.control
                              : theme.textTheme.secondary.copyWith(
                                  fontSize: theme.textTheme.control.fontSize,
                                  height: theme.textTheme.control.height,
                                ),
                          ink,
                        )
                        .copyWith(color: ink),
                    iconSize: part.look.iconSize ?? 20,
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
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
