/// A list whose rows can be moved.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme.dart';
import '../pressable/pressable.dart';

import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/styled.dart';
import '../../parts/corners.dart';

/// A list whose rows can be dragged into another order.
///
/// It doesn't scroll by itself: put it into the page's scroll view.
///
/// ```dart
/// LedgerReorderableList<String>(items: names, labelOf: (n) => n, onReorder: (from, to) => setState(() => names.insert(to, names.removeAt(from))), itemBuilder: (context, n) => Text(n))
/// ```
class LedgerReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items].
  const LedgerReorderableList({
    required this.items,
    required this.onReorder,
    required this.labelOf,
    required this.itemBuilder,
    this.keyOf,
    this.style,
    super.key,
  });

  /// The items.
  final List<T> items;

  /// Called when the item at `from` was moved to `to`; both are counted before
  /// the move.
  final void Function(int from, int to) onReorder;

  /// The name of an item for a screen reader.
  final String Function(T item) labelOf;

  /// Builds the row of an item.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// What tells one item from the others; null takes the item itself.
  final Object Function(T item)? keyOf;

  /// Its style, over [LedgerComponentThemes.row]. `foregroundColor` and
  /// `iconSize` are the handle's.
  ///
  /// Doesn't use `overlayColor` and `textStyle`. Also uses `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ObjectFlagProperty<Object?>.has('onReorder', onReorder));
    properties.add(ObjectFlagProperty<Object?>.has('labelOf', labelOf));
    properties.add(ObjectFlagProperty<Object?>.has('itemBuilder', itemBuilder));
    properties.add(ObjectFlagProperty<Object?>.has('keyOf', keyOf));
    properties.add(IterableProperty<T>('items', items));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.row], const {});
    final rule = so.side ?? BorderSide(color: so.sideColor ?? t.hairline);
    return RawReorderableList<T>(
      items: items,
      onReorder: onReorder,
      labelOf: labelOf,
      keyOf: keyOf,
      shrinkWrap: true,
      itemBuilder: (context, item, reorder) => so.bounded(
        DecoratedBox(
          decoration: BoxDecoration(
            color: so.backgroundColor ?? t.background,
            borderRadius: ledgerGivesCorners(so)
                ? ledgerRadius(t, so, RawCorner.none)
                : null,
            border: Border(bottom: rule),
          ),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding:
                      so.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(vertical: LedgerSpacing.s12),
                  child: itemBuilder(context, item),
                ),
              ),
              reorder.buildHandle(
                (context, states, _) => RawTapTargetPadding(
                  minSize: so.tapTargetSize,
                  alignment: AlignmentDirectional.centerEnd,
                  // The keyboard's focus: the double rule under the grip.
                  child: LedgerFocusRing(
                    borderRadius: BorderRadius.zero,
                    color: t.textPrimary,
                    shown: states.contains(WidgetState.focused),
                    child: LedgerRoleGlyph(
                      RawGlyph.dragHandle,
                      LucideIcons.gripVertical,
                      size: so.iconSize ?? LedgerIconSize.i18,
                      color: so.foregroundColor ?? t.textTertiary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      proxyDecorator: (child, index, animation) => DecoratedBox(
        decoration: RawBoxDecoration(
          color: so.backgroundColor ?? t.surface,
          borderRadius: ledgerGivesCorners(so)
              ? ledgerRadius(t, so, RawCorner.none)
              : null,
          boxShadow: so.lift(t.menuShadow),
        ),
        child: child,
      ),
    );
  }
}
