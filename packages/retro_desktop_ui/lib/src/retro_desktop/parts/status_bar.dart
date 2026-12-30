import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';

/// The colours of a phone's status bar that can be read on [ground].
SystemUiOverlayStyle retroDesktopStatusBarOver(Color ground) {
  final light = ground.computeLuminance() > .18;
  return SystemUiOverlayStyle(
    statusBarColor: const Color(0x00000000),
    statusBarBrightness: light ? Brightness.light : Brightness.dark,
    statusBarIconBrightness: light ? Brightness.dark : Brightness.light,
  );
}
