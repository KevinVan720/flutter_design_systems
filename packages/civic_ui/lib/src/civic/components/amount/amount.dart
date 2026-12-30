import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../format.dart';
import '../../theme.dart';
import '../../parts/words.dart';

/// A currency for [CivicAmount]: its [symbol], and its names for a screen
/// reader.
@immutable
class CivicCurrency {
  /// A currency with [symbol].
  const CivicCurrency({
    required this.symbol,
    required this.one,
    required this.many,
    required this.minorOne,
    required this.minorMany,
  });

  /// The euro.
  static const euro = CivicCurrency(
    symbol: '€',
    one: 'euro',
    many: 'euros',
    minorOne: 'cent',
    minorMany: 'cents',
  );

  /// The pound.
  static const pound = CivicCurrency(
    symbol: '£',
    one: 'pound',
    many: 'pounds',
    minorOne: 'penny',
    minorMany: 'pence',
  );

  /// The dollar.
  static const dollar = CivicCurrency(
    symbol: r'$',
    one: 'dollar',
    many: 'dollars',
    minorOne: 'cent',
    minorMany: 'cents',
  );

  /// The symbol, such as "€".
  final String symbol;

  /// The name for one, such as "euro".
  final String one;

  /// The name for several, such as "euros".
  final String many;

  /// The name for one hundredth, such as "cent".
  final String minorOne;

  /// The name for several hundredths, such as "cents".
  final String minorMany;

  /// The amount as a screen reader says it, such as "62 euros 50 cents";
  /// [minorUnits] is in cents.
  ///
  /// In other languages than English, [euro], [pound] and [dollar] give the
  /// amount with its symbol.
  String read(BuildContext context, int minorUnits) {
    if (!civicEnglish(context) &&
        (this == euro || this == pound || this == dollar)) {
      return CivicAmount.show(
        minorUnits,
        localizations: RawWidgetsLocalizations.of(context),
        currency: this,
      );
    }
    final whole = minorUnits.abs() ~/ 100;
    final part = minorUnits.abs() % 100;
    final words = [
      if (whole > 0 || part == 0) CivicFormat.plural(context, whole, one, many),
      if (part > 0) CivicFormat.plural(context, part, minorOne, minorMany),
    ].join(' ');
    if (minorUnits >= 0) return words;
    return civicEnglish(context) ? 'minus $words' : '−$words';
  }

  @override
  bool operator ==(Object other) =>
      other is CivicCurrency &&
      other.symbol == symbol &&
      other.one == one &&
      other.many == many &&
      other.minorOne == minorOne &&
      other.minorMany == minorMany;

  @override
  int get hashCode => Object.hash(symbol, one, many, minorOne, minorMany);
}

/// An amount of money, such as "€62.50". A screen reader says "62 euros 50
/// cents".
///
/// ```dart
/// CivicAmount(6250)
/// ```
class CivicAmount extends StatelessWidget {
  /// An amount of [minorUnits], in cents.
  const CivicAmount(
    this.minorUnits, {
    super.key,
    this.currency = CivicCurrency.euro,
    this.cents = false,
    this.textStyle,
    this.style,
  });

  /// The amount in cents: 6250 for "€62.50".
  final int minorUnits;

  /// The currency.
  final CivicCurrency currency;

  /// Whether a whole amount shows its cents, as "€60.00".
  final bool cents;

  /// The text style, over that of [style].
  final TextStyle? textStyle;

  /// Its style, over [CivicThemeData.amountStyle].
  ///
  /// Uses only `foreground` and `textStyle`.
  final CivicStyle? style;

  /// The amount as text, such as "€62.50".
  static String show(
    int minorUnits, {
    required RawWidgetsLocalizations localizations,
    CivicCurrency currency = CivicCurrency.euro,
    bool cents = false,
  }) {
    final magnitude = minorUnits.abs();
    final places = cents || magnitude % 100 != 0 ? 2 : 0;
    final figure = localizations.formatDecimal(
      magnitude / 100,
      fractionDigits: places,
    );
    final shown = '${currency.symbol}$figure';
    return minorUnits < 0 ? '−$shown' : shown;
  }

  @override
  Widget build(BuildContext context) {
    final shown = show(
      minorUnits,
      currency: currency,
      cents: cents,
      localizations: RawWidgetsLocalizations.of(context),
    );
    final so = RawStyleOf([style, context.civicTheme.amountStyle], const {});
    return Semantics(
      label: currency.read(context, minorUnits),
      excludeSemantics: true,
      child: Text(
        // Isolated, so the sign, the symbol and the figure keep their
        // order in right-to-left words.
        '\u2068$shown\u2069',
        style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()])
            .copyWith(color: so.foregroundColor)
            .merge(so.textStyle)
            .merge(textStyle),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('minorUnits', minorUnits))
      ..add(StringProperty('currency', currency.symbol))
      ..add(FlagProperty('cents', value: cents, ifTrue: 'cents'))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
