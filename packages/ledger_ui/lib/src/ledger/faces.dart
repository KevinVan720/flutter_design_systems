import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';

/// The three fonts of a Ledger theme: [sans], [serif] and [mono].
///
/// A font of your own is named by the family in your pubspec. Give its
/// `capHeight` too, so that labels are centred.
///
/// ```dart
/// LedgerThemeData.light().copyWith(typeface: LedgerTypeface.standard.copyWith(serif: const RawTypeface(family: 'Fraunces', capHeight: .7)))
/// ```
@immutable
class LedgerTypeface with Diagnosticable {
  /// Ledger's fonts, where no others are given.
  const LedgerTypeface({
    this.sans = interTight,
    this.serif = instrumentSerif,
    this.mono = plexMono,
  });

  /// Ledger's own fonts: Inter Tight, Instrument Serif and IBM Plex Mono.
  static const LedgerTypeface standard = LedgerTypeface();

  /// Inter Tight, which comes with the package.
  static const RawTypeface interTight = RawTypeface(
    family: 'InterTight',
    package: ledgerFontPackage,
    capHeight: 1490 / 2048,
  );

  /// Instrument Serif, which comes with the package.
  static const RawTypeface instrumentSerif = RawTypeface(
    family: 'InstrumentSerif',
    package: ledgerFontPackage,
    capHeight: .72,
  );

  /// IBM Plex Mono, which comes with the package.
  static const RawTypeface plexMono = RawTypeface(
    family: 'PlexMono',
    package: ledgerFontPackage,
    capHeight: .698,
  );

  /// The font of most text.
  final RawTypeface sans;

  /// The font of titles and large amounts.
  final RawTypeface serif;

  /// The font of amounts in rows, dates and notes.
  final RawTypeface mono;

  /// A copy with the given fonts replaced.
  LedgerTypeface copyWith({
    RawTypeface? sans,
    RawTypeface? serif,
    RawTypeface? mono,
  }) => LedgerTypeface(
    sans: sans ?? this.sans,
    serif: serif ?? this.serif,
    mono: mono ?? this.mono,
  );

  /// [a] in the first half of [t], [b] in the second.
  static LedgerTypeface lerp(LedgerTypeface a, LedgerTypeface b, double t) =>
      t < .5 ? a : b;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LedgerTypeface &&
          other.sans == sans &&
          other.serif == serif &&
          other.mono == mono;

  @override
  int get hashCode => Object.hash(sans, serif, mono);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTypeface>('sans', sans))
      ..add(DiagnosticsProperty<RawTypeface>('serif', serif))
      ..add(DiagnosticsProperty<RawTypeface>('mono', mono));
  }
}
