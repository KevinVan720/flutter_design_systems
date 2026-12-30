/// Hologram's texts that ui_core's RawWidgetsLocalizations doesn't have. They
/// are English unless the app gives its own.
library;

import 'package:flutter/widgets.dart';

/// Hologram's texts that ui_core's `RawWidgetsLocalizations` doesn't have.
///
/// They are English in every language. For others, extend this class and give
/// it to the app with a `LocalizationsDelegate<HologramLocalizations>` in its
/// `localizationsDelegates`.
///
/// ```dart
/// Text(HologramLocalizations.of(context).playLabel)
/// ```
@immutable
class HologramLocalizations {
  /// The texts in English.
  const HologramLocalizations();

  /// The app's texts for the language at [context], or those in English.
  static HologramLocalizations of(BuildContext context) =>
      Localizations.of<HologramLocalizations>(context, HologramLocalizations) ??
      const HologramLocalizations();

  /// The name of the button that starts a carousel: "Play".
  String get playLabel => 'Play';

  /// The name of the button that pauses a carousel: "Pause".
  String get pauseLabel => 'Pause';
}
