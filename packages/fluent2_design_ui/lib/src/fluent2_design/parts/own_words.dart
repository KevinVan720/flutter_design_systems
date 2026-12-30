// Fluent 2's own words for a picker's title, and when a part shows them rather than ui_core's.
import 'package:flutter/widgets.dart';

import '../localizations.dart';

/// A text of [Fluent2Localizations], or null when it is still English in an app
/// of another language. The component then uses Flutter's or ui_core's text.
String? fluent2LocalizedString(
  BuildContext context,
  String Function(Fluent2Localizations words) word,
) {
  final own = word(Fluent2Localizations.of(context));
  final english =
      (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en';
  return english || own != word(const Fluent2LocalizationsEn()) ? own : null;
}
