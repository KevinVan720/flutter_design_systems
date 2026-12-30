import 'package:flutter/widgets.dart';

// Civic's chrome words: Civic's own house word in English, the platform's
// word in another language, where the platform has one. The platform's
// words are ui_core's (RawWidgetsLocalizations).

/// Whether the app is in English.
bool civicEnglish(BuildContext context) =>
    (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en';

/// [house] in English, else [platform].
String civicLocalizedText(
  BuildContext context,
  String house,
  String platform,
) => civicEnglish(context) ? house : platform;
