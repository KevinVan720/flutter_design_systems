// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

void main() => runApp(
  WidgetsApp(
    color: const Color(0xFF2563EB),
    localizationsDelegates: RawWidgetsLocalizations.delegates,
    supportedLocales: RawWidgetsLocalizations.supportedLocales,
    builder: (context, child) => const Placeholder(),
  ),
);
