import 'package:ui_core/ui_core.dart' show RawDensity;

/// How high Ledger's buttons, fields and rows are: Ledger's name for ui_core's [RawDensity].
///
/// A theme from [LedgerThemeData.light] or [LedgerThemeData.dark] is compact on macOS, Windows and Linux and standard
/// elsewhere. The area that can be pressed doesn't get smaller with it.
///
/// ```dart
/// LedgerTheme(
///   data: LedgerThemeData.light().copyWith(density: RawDensity.compact),
///   child: page,
/// )
/// ```
typedef LedgerDensity = RawDensity;
