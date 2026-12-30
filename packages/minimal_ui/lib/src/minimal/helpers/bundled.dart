/// Lucide's thin icons, and Flutter's texts in the app's language.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../internal/lucide_cut.g.dart';

/// Lucide's [icon] in its thin version, or null when there is none.
IconData? minimalLucideCutOf(IconData icon) => (icon.matchTextDirection
    ? minimalLucideCutMirrored
    : minimalLucideCut)[icon.codePoint];

/// [RawWidgetsLocalizations.widgetsDelegate], under its old name.
@Deprecated(
  'Use RawWidgetsLocalizations.widgetsDelegate. This was deprecated in minimal_ui 5.0.0.',
)
LocalizationsDelegate<WidgetsLocalizations>
get minimalWidgetsLocalizationsDelegate =>
    RawWidgetsLocalizations.widgetsDelegate;
