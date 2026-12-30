import 'package:flutter/widgets.dart';

/// Whether a `RawGradientHost` waits for its shader in a browser: in an app, not in a widget test, where time stands
/// still and it would wait for good. A test of the waiting itself sets it.
bool gradientHostWaits = WidgetsBinding.instance is WidgetsFlutterBinding;
