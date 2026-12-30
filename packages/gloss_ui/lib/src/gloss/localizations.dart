/// Gloss's own strings.
library;

import 'package:flutter/widgets.dart';

/// The strings that ui_core's `RawWidgetsLocalizations` doesn't have, in
/// English. For another language, subclass it and add a
/// `LocalizationsDelegate<GlossLocalizations>` to the app's
/// `localizationsDelegates`.
///
/// ```dart
/// Text(GlossLocalizations.of(context).chooseFilesLabel)
/// ```
@immutable
class GlossLocalizations {
  /// English.
  const GlossLocalizations();

  /// The app's [GlossLocalizations], or the English ones.
  static GlossLocalizations of(BuildContext context) =>
      Localizations.of<GlossLocalizations>(context, GlossLocalizations) ??
      const GlossLocalizations();

  /// The button of a [GlossFileDrop] without a label of its own ("Choose
  /// files").
  String get chooseFilesLabel => 'Choose files';
}
