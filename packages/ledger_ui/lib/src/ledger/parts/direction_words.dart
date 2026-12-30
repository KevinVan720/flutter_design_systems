import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

/// Flutter's own texts for widgets in the languages of ui_core. Use
/// [RawWidgetsLocalizations.widgetsDelegate] instead.
@Deprecated(
  'Use RawWidgetsLocalizations.widgetsDelegate. This was deprecated in ledger_ui 5.0.0.',
)
const LocalizationsDelegate<WidgetsLocalizations>
ledgerWidgetsLocalizationsDelegate = RawWidgetsLocalizations.widgetsDelegate;
