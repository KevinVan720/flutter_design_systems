import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Flutter's own texts in the languages of ui_core.
/// [RawWidgetsLocalizations.delegates] has them already.
@Deprecated(
  "Use RawWidgetsLocalizations.widgetsDelegate, Flutter's widget words in "
  "ui_core's languages. This was deprecated in clay_ui 5.0.0 and goes in 6.0.",
)
const LocalizationsDelegate<Object?> clayWidgetsLocalizationsDelegate =
    RawWidgetsLocalizations.widgetsDelegate;
