/// The row of an option in the list of a select, a combobox and a tag input: one
/// drawing, so that the three read as one list.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material.dart';
import '../menus.dart';
import '../theme.dart';
import 'corners.dart';
import 'slot.dart';

/// How tall an option's row is where the field it belongs to is [field] tall.
double applianceOptionHeight(double field) => field - ApplianceSpacing.tight;

/// An option reading [label], its lamp lit where it is [chosen]. The one the
/// pointer or the keys are on ([lit]) is a key held down.
class ApplianceOptionRow extends StatelessWidget {
  /// A row [height] tall in [states].
  const ApplianceOptionRow({
    super.key,
    required this.label,
    required this.height,
    required this.chosen,
    required this.lit,
    required this.states,
    this.enabled = true,
    this.leading,
  });

  /// Its words, mostly a [Text].
  final Widget label;

  /// How tall it is.
  final double height;

  /// Whether it is the value, or one of them.
  final bool chosen;

  /// Whether the pointer or the keys are on it.
  final bool lit;

  /// Its states, which a menu's style may read.
  final Set<WidgetState> states;

  /// Whether it can be chosen.
  final bool enabled;

  /// A glyph before the words.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final row = RawStyleOf([theme.menuStyle], states);
    final words = row.foregroundColor ?? (enabled ? c.text : c.textDisabled);
    final face = ApplianceSurfaceDecoration(
      top: lit ? c.keyDownTop : c.keyDownTop.withValues(alpha: 0),
      bottom: lit ? c.keyDownBottom : c.keyDownBottom.withValues(alpha: 0),
      lift: lit ? -0.6 : 0,
      travel: lit ? 0.6 : 0,
      radius: BorderRadius.circular(
        theme.radiusTrough - ApplianceSpacing.tight,
      ),
      foreground: words,
    );
    return SizedBox(
      height: height,
      child: AnimatedApplianceSurface(
        // In the list's plate, concentric with the plate's corners.
        decoration: applianceNestedDecoration(
          context,
          ApplianceNested.menuRow,
          row.backgroundColor == null ? RawStyleOf(const [], states) : row,
          face,
          states: states,
          kind: ApplianceMenuRow,
        ),
        child: Padding(
          padding:
              row.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(horizontal: ApplianceSpacing.medium),
          child: Row(
            children: [
              if (leading case final glyph?) ...[
                IconTheme.merge(
                  data: IconThemeData(size: 18, color: words),
                  child: glyph,
                ),
                const SizedBox(width: ApplianceSpacing.small),
              ],
              Expanded(
                child: applianceSlot(
                  label,
                  row.text(
                    theme.textTheme.body.copyWith(
                      color: words,
                      fontWeight: chosen ? FontWeight.w600 : FontWeight.w400,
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
              const SizedBox(width: ApplianceSpacing.medium),
              ApplianceLamp(lit: chosen),
            ],
          ),
        ),
      ),
    );
  }
}
