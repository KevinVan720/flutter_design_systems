import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/cap_center.dart';
import '../../parts/corners.dart';
import '../../parts/face.dart';
import '../../parts/styled.dart';
import '../../style.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../parts/end_glyph.dart';
import '../../parts/content.dart';

/// A chip that is selected or not, such as a filter.
///
/// Put several into a [LedgerChipRow].
///
/// ```dart
/// LedgerChip(Text('Groceries'), count: 12, selected: filter == 'Groceries', onTap: () => pick('Groceries'))
/// ```
class LedgerChip extends StatelessWidget {
  /// A chip labelled [label].
  const LedgerChip(
    this.label, {
    this.selected = false,
    this.onTap,
    this.icon,
    this.count,
    this.focusNode,
    this.style,
    super.key,
  }) : assert(count == null || count >= 0);

  /// Its label.
  final Widget label;

  /// Whether it is selected.
  final bool selected;

  /// Called when pressed; null disables it.
  final VoidCallback? onTap;

  /// Its icon.
  final Widget? icon;

  /// A number after the label.
  final int? count;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [LedgerComponentThemes.chip].
  ///
  /// Also uses `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(ledgerSlotProperty('label', label))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(ledgerSlotProperty('icon', icon, defaultValue: null))
      ..add(IntProperty('count', count, defaultValue: null))
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    // Shown without letting it change, it is in pencil: the third ink.
    final ink = selected
        ? t.surface
        : onTap == null
        ? t.textTertiary
        : t.textSecondary;
    // The chosen fill and its ink come and go in Ledger's one motion.
    final face = Builder(
      builder: (context) {
        final so = LedgerStyleOf(
          [style, t.components.chip],
          {
            ...LedgerPressStates.of(context),
            if (selected) WidgetState.selected,
            if (onTap == null) WidgetState.disabled,
          },
        );
        final least = so.minimumSize;
        return LedgerSurface(
          style: so.dress(
            LedgerSurfaceStyle(
              foregroundColor: ink,
              quiet: selected
                  ? t.surface.withValues(alpha: _countOnInk)
                  : t.textTertiary,
              decoration: BoxDecoration(
                color: selected ? t.textPrimary : t.surface,
                borderRadius: ledgerRadius(t, so, RawCorner.full),
                border: Border.all(color: selected ? t.textPrimary : t.border),
              ),
            ),
          ),
          builder: (context, s, _) {
            final words = so.textStyleIn(
              t.meta.medium.sized(11).line(_labelLine).tracked(.02),
              s.foregroundColor,
            );
            final tall = RawControlBox.grownHeight(
              context,
              math.max(heightOf(t), least?.height ?? 0),
              words,
            );
            return Container(
              constraints: so.sized(
                BoxConstraints(
                  minWidth: least?.width ?? 0,
                  minHeight: tall,
                  maxHeight: tall,
                ),
              ),
              padding:
                  so.padding(Directionality.of(context)) ??
                  EdgeInsetsDirectional.only(
                    start: icon == null ? _pad : _padGlyph,
                    end: count == null ? _pad : _padGlyph,
                  ),
              decoration: s.decoration,
              // Its own width under a loose one: a Container's alignment would
              // stretch it.
              child: Center(
                widthFactor: 1,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: _gap,
                  children: [
                    if (icon != null)
                      ledgerIcon(
                        context,
                        icon!,
                        size: so.iconSize ?? LedgerIconSize.i14,
                        color: s.foregroundColor,
                      ),
                    Flexible(
                      child: ledgerCapCenter(
                        words,
                        ledgerText(
                          label,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: words,
                        ),
                      ),
                    ),
                    if (count != null)
                      ledgerCapCenter(
                        t.meta,
                        Text(
                          RawWidgetsLocalizations.of(context)
                              .formatDecimal(count!),
                          softWrap: false,
                          style: t.meta
                              .sized(11)
                              .line(_labelLine)
                              .colored(s.quiet ?? t.textTertiary),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    final rest = LedgerStyleOf([style, t.components.chip], const {});
    return RawTapTargetPadding(
      minSize: rest.tapTargetSize,
      child: LedgerPressable(
        focusNode: focusNode,
        onTap: onTap,
        semanticLabel: ledgerTextOf(label),
        value: count == null
            ? null
            : RawWidgetsLocalizations.of(context).formatDecimal(count!),
        selected: selected,
        borderRadius: ledgerRadius(t, rest, RawCorner.full),
        child: face,
      ),
    );
  }

  // DERIVED from the filter pill (`.filter`: 32 tall, 0 13, 500 11/30).
  /// The height of a chip in [t].
  static double heightOf(LedgerThemeData t) =>
      t.density.height(_height, least: _floor);

  static const double _height = 32;
  static const double _floor = 24;
  // The words on a line of their own, inside the pill: RawCapCenter sets
  // their capitals on its middle, and the ring stays out of their box.
  static const double _labelLine = 16;
  static const double _pad = 12;
  static const double _padGlyph = 10;
  static const double _gap = 6;
  static const double _countOnInk = .72;
}

/// Chips in a row, which wrap onto more lines.
///
/// ```dart
/// LedgerChipRow(semanticLabel: 'Categories', children: [for (final c in categories) LedgerChip(Text(c.name), count: c.count, selected: picked.contains(c), onTap: () => toggle(c))])
/// ```
class LedgerChipRow extends StatelessWidget {
  /// A row of [children].
  const LedgerChipRow({required this.children, this.semanticLabel, super.key});

  /// The chips.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      StringProperty('semanticLabel', semanticLabel, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: semanticLabel,
    // The chips' faces stand the gap apart, their targets reaching into the
    // room between (ui_core's RawChipGroup).
    child: RawChipGroup(
      spacing: _gap,
      runSpacing: _gap,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    ),
  );

  // DERIVED from `.filters`, 6 apart.
  static const double _gap = 6;
}
