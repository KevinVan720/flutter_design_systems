/// The texts that Pixel's components have by themselves, in English.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The strings that ui_core's `RawWidgetsLocalizations` doesn't have, in
/// English. For another language, subclass it and add a
/// `LocalizationsDelegate<PixelLocalizations>` to the app's
/// `localizationsDelegates`.
///
/// ```dart
/// Text(PixelLocalizations.of(context).playLabel)
/// ```
@immutable
class PixelLocalizations {
  /// The English texts.
  const PixelLocalizations();

  /// The texts for [context].
  static PixelLocalizations of(BuildContext context) =>
      Localizations.of<PixelLocalizations>(context, PixelLocalizations) ??
      ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
          ? const PixelLocalizations()
          : _PixelLocalizationsShared(RawWidgetsLocalizations.of(context)));

  /// The name of the button that lets a carousel turn by itself: "Play" in
  /// English.
  String get playLabel => 'Play';

  /// The name of the button that stops a carousel: "Pause" in English.
  String get pauseLabel => 'Pause';

  /// The name of the checkbox that selects every row on a page of a data table:
  /// "Select all" in English.
  String get selectAllLabel => 'Select all';
}

// Pixel's words in another language when the app gives none: ui_core's where
// it has the word, English where it has none.
class _PixelLocalizationsShared extends PixelLocalizations {
  const _PixelLocalizationsShared(this._shared);

  final RawWidgetsLocalizations _shared;

  @override
  String get selectAllLabel => _shared.selectAllButtonLabel;
}
