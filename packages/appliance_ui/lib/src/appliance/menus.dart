/// [ApplianceMenuRow], the row of all menus.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/control_light.dart';
import 'shared/corners.dart';
import 'material.dart';
import 'shared/slot.dart';
import 'theme.dart';

/// A row of an open menu, for a menu of your own. It only draws the row for its [states]; the menu handles presses and
/// the focus.
///
/// ```dart
/// ApplianceMenuRow(label: const Text('Rename'), states: const {WidgetState.hovered})
/// ```
class ApplianceMenuRow extends StatelessWidget {
  /// A row with [label] in [states].
  const ApplianceMenuRow({
    super.key,
    required this.label,
    required this.states,
    this.enabled = true,
    this.selected,
    this.isDestructiveAction = false,
    this.leading,
    this.trailing,
    this.style,
  });

  /// The label: a [Text] or any widget.
  final Widget label;

  /// Its states, as hovered or pressed.
  final Set<WidgetState> states;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it is the chosen option, with a light at the end; null for an action, which has no light.
  final bool? selected;

  /// Whether the action destroys something; the row is then in the danger colour.
  final bool isDestructiveAction;

  /// An icon before the label.
  final Widget? leading;

  /// A widget at the end, as a shortcut.
  final Widget? trailing;

  /// Its style, over [ApplianceThemeData.menuStyle].
  ///
  /// Also uses `iconSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final on = enabled && !states.contains(WidgetState.disabled);
    final choice = selected != null;
    final lit =
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.hovered);
    final down =
        on && (states.contains(WidgetState.pressed) || (choice && lit));
    // The lamp is the keys'. The pointer's command, and the one a list opens
    // on, has a quiet fill.
    final lamp = on && !choice ? applianceControlLight(states) : 0.0;
    final quiet = on && !choice && lit && lamp == 0;
    final row = RawStyleOf([style, theme.menuStyle], states);
    final words =
        row.foregroundColor ??
        (!on
            ? c.textDisabled
            : isDestructiveAction
            ? c.danger
            : c.text);
    // A lit command's row is backlit in the lamp's colour, faintly, behind
    // its lit legend.
    final backlight = quiet
        ? c.text.withValues(alpha: 0.08)
        : c.signal.withValues(alpha: down ? 0 : lamp * 0.16);
    final face = ApplianceSurfaceDecoration(
      top: down ? c.keyDownTop : backlight,
      bottom: down ? c.keyDownBottom : backlight,
      lift: down ? -0.6 : 0,
      travel: down ? 0.6 : 0,
      radius: BorderRadius.circular(
        theme.radiusTrough - ApplianceSpacing.tight,
      ),
      foreground: words,
    );
    return ConstrainedBox(
      constraints: row.boxOf(BoxConstraints(minHeight: theme.controlHeight)),
      child: AnimatedApplianceSurface(
        // In a menu's plate, concentric with the plate's corners. The menu
        // style dresses the row where it gives it a fill; else only the
        // row's own style does.
        decoration: applianceNestedDecoration(
          context,
          ApplianceNested.menuRow,
          row.backgroundColor == null ? RawStyleOf(const [], states) : row,
          face,
          own: style,
          states: states,
          kind: ApplianceMenuRow,
        ),
        child: Padding(
          padding:
              row.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(horizontal: ApplianceSpacing.medium),
          child: Row(
            children: [
              if (leading != null) ...[
                // The glyph grows with the words beside it.
                IconTheme.merge(
                  data: IconThemeData(
                    size: MediaQuery.textScalerOf(context)
                        .scale(row.iconSize ?? 18),
                    color: words,
                  ),
                  child: leading!,
                ),
                const SizedBox(width: ApplianceSpacing.medium),
              ],
              Expanded(
                child: applianceSlot(
                  label,
                  row.text(
                    theme.textTheme.body.copyWith(
                      color: words,
                      decoration: lamp > 0 ? TextDecoration.underline : null,
                      decorationColor: c.signal.withValues(alpha: lamp),
                      decorationThickness: 1.5,
                      fontWeight: selected ?? false
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                  (words, style) => RawCapCenter(
                    capHeightFactor: theme.capHeightFactor,
                    child: Text(
                      words,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style,
                    ),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: ApplianceSpacing.medium),
                DefaultTextStyle.merge(
                  style: theme.textTheme.secondary.copyWith(
                    color: on ? c.textMuted : c.textDisabled,
                  ),
                  child: trailing!,
                ),
              ],
              if (selected != null) ...[
                const SizedBox(width: ApplianceSpacing.medium),
                ApplianceControlLamp(lit: selected!, states: states),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        DiagnosticsProperty<bool>('selected', selected, defaultValue: null),
      );
  }
}
