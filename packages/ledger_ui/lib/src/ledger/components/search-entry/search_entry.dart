import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../chrome_metrics.dart';
import '../../parts/cap_center.dart';
import '../../parts/corners.dart';
import '../../theme.dart';
import '../inputs/inputs.dart';
import '../pressable/pressable.dart';
import '../../localizations.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// A button that looks like a search field and opens the search, with a second
/// one for filters.
///
/// Nothing can be typed in it; use a [LedgerSearchField] for that.
///
/// ```dart
/// LedgerSearchEntry(hintText: 'Search entries', onTap: () => open('/search'), onFilterPressed: openFilters, filterCount: 2)
/// ```
class LedgerSearchEntry extends StatelessWidget {
  /// A button that opens the search.
  const LedgerSearchEntry({
    required this.onTap,
    this.hintText,
    this.semanticLabel,
    this.onFilterPressed,
    this.filterLabel,
    this.filterCount = 0,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : assert(filterCount >= 0);

  /// Called when it is pressed.
  final VoidCallback onTap;

  /// Its text; null says "Search" in the app's language.
  final String? hintText;

  /// The name for a screen reader; null reads the [hintText].
  final String? semanticLabel;

  /// Called when the filter button is pressed; null shows none.
  final VoidCallback? onFilterPressed;

  /// The name of the filter button for a screen reader; null takes
  /// [LedgerLocalizations.filters].
  final String? filterLabel;

  /// How many filters are set, as a number on the filter button; 0 shows none.
  final int filterCount;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [LedgerComponentThemes.textField].
  ///
  /// Also uses `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onFilterPressed',
          onFilterPressed,
        ),
      )
      ..add(StringProperty('filterLabel', filterLabel, defaultValue: null))
      ..add(IntProperty('filterCount', filterCount))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.textField], const {});
    // The filter square stands the field's height each way.
    final square = so
        .sized(
          BoxConstraints.tight(
            const Size.square(LedgerChromeMetrics.searchHeight),
          ),
        )
        .maxHeight;
    final round = ledgerRadius(t, so, RawCorner.full);
    return Row(
      spacing: _gap,
      children: [
        Expanded(
          child: LedgerSearchField(
            hintText: hintText,
            semanticLabel: semanticLabel,
            onTap: onTap,
            focusNode: focusNode,
            autofocus: autofocus,
            style: style,
          ),
        ),
        if (onFilterPressed != null)
          LedgerPressable(
            onTap: onFilterPressed,
            semanticLabel:
                (filterLabel ?? LedgerLocalizations.of(context).filters),
            value: filterCount > 0
                ? LedgerLocalizations.of(context).filtersInForce(filterCount)
                : null,
            borderRadius: round.resolve(Directionality.of(context)),
            child: SizedBox.square(
              dimension: square,
              child: DecoratedBox(
                decoration: so.paper(
                  BoxDecoration(
                    color: t.surface,
                    borderRadius: ledgerStep(t, RawCorner.full),
                    border: Border.all(color: t.border),
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      LucideIcons.slidersHorizontal,
                      size: so.iconSize ?? LedgerChromeMetrics.searchGlyph,
                      color: so.foregroundColor ?? t.textPrimary,
                    ),
                    if (filterCount > 0)
                      PositionedDirectional(
                        top: _markOnGlyph - _knock,
                        end: _markOnGlyph - _knock,
                        // Knocked out of the glyph by a ring of the paper:
                        // ink never lies over ink.
                        child: Container(
                          padding: const EdgeInsets.all(_knock),
                          decoration: BoxDecoration(
                            color: t.surface,
                            borderRadius: BorderRadius.circular(_mark),
                          ),
                          child: Container(
                            constraints: const BoxConstraints(
                              minWidth: _mark,
                              minHeight: _mark,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: LedgerSpacing.s4,
                            ),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: t.accent,
                              borderRadius: BorderRadius.circular(_mark),
                            ),
                            child: ledgerCapCenter(
                              t.tag,
                              Text(
                                RawWidgetsLocalizations.of(context)
                                    .formatDecimal(filterCount),
                                textScaler: TextScaler.noScaling,
                                style: t.tag.line(_mark).colored(t.onAccent),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  // The filter square is the field's 46, 8 from it; its mark 16.
  static const double _gap = 8;
  static const double _mark = 16;
  // The count's mark seated on the sliders glyph's upper corner, measured
  // from the glyph's box to its drawn ink.
  static const double _markOnGlyph = 5;
  static const double _knock = 2;
}
