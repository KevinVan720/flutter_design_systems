/// Checks for widget tests that find what is wrong in any design: a tap target
/// smaller than it looks, a text field without a name, text cut off, a label
/// out of the middle.
///
/// Run one with `tester.runDesignCheck` and expect `hasNoDesignProblems`. They
/// work with Material, Cupertino and your own widgets; the few that need a
/// widget of ui_core say so.
library;

export 'src/checks.dart';
