/// The texts of Keycap's components that ui_core doesn't have.
library;

import 'package:flutter/widgets.dart';

/// The texts of Keycap's components that ui_core doesn't have, such as "Choose
/// a file". They are in English. For another language, extend this class and
/// load it with a `LocalizationsDelegate` of your own.
///
/// ```dart
/// Text(KeycapLocalizations.of(context).chooseFileLabel)
/// ```
@immutable
class KeycapLocalizations {
  /// For a class that extends it.
  const KeycapLocalizations();

  /// The texts at [context].
  static KeycapLocalizations of(BuildContext context) =>
      Localizations.of<KeycapLocalizations>(context, KeycapLocalizations) ??
      ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
          ? const KeycapLocalizations()
          : const _KeycapLocalizationsShared());

  /// The state of a timeline entry that is done: "done".
  String get doneLabel => 'done';

  /// The state of the current timeline entry: "under way".
  String get underWayLabel => 'under way';

  /// The state of a timeline entry that is still to come: "to come".
  String get toComeLabel => 'to come';

  /// The label of the button of a file drop: "Choose a file".
  String get chooseFileLabel => 'Choose a file';

  /// The name of a row's checkbox: "Select row", or "Select Basil" with the
  /// name of the [row].
  String? selectRowLabel(String? row) =>
      row == null ? 'Select row' : 'Select $row';
}

// Keycap's words in another language when the app gives none: English, but
// a row's box is named by its row alone, as before ui_core has a word for it.
class _KeycapLocalizationsShared extends KeycapLocalizations {
  const _KeycapLocalizationsShared();

  @override
  String? selectRowLabel(String? row) => row;
}
