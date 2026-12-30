import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The texts of Flutter's own widgets, in ui_core's languages. [CivicApp]
/// already has them.
@Deprecated(
  "Use RawWidgetsLocalizations.widgetsDelegate, Flutter's widget words in "
  "ui_core's languages. This was deprecated in civic_ui 5.0.0 and goes in 6.0.",
)
const LocalizationsDelegate<Object?> civicWidgetsLocalizationsDelegate =
    RawWidgetsLocalizations.widgetsDelegate;
