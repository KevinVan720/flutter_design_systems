import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart' show GlassSettings;
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

/// Stint as in a browser on a Mac: narrow it is a phone's app or an iPad's, wide a Mac's.
Widget stint(StintLaunch launch, StintRepository repository) => RawPlatformScope(
  platform: TargetPlatform.macOS,
  child: StintLiquidGlassDesign(launch: launch, repository: repository),
);

/// The same with plain panes, for checks that never look at a picture: glass takes one of the page for every frame, and on a processor that is
/// two thirds of their time. What stands where and what is heard is as with glass; `pages_test.dart` draws every page with it.
Widget stintPlain(StintLaunch launch, StintRepository repository) => GlassSettings(glass: false, child: stint(launch, repository));

bool _loaded = false;

/// The edition's own faces, once.
Future<void> loadFaces() async {
  if (_loaded) return;
  _loaded = true;
  for (final (family, faces) in const [
    ('Roboto', ['Roboto-Light', 'Roboto-Regular', 'Roboto-Medium', 'Roboto-SemiBold', 'Roboto-Bold']),
    ('NotoSansArabic', ['NotoSansArabic-400', 'NotoSansArabic-700']),
  ]) {
    final loader = FontLoader(family);
    for (final face in faces) {
      loader.addFont(File('assets/fonts/$face.ttf').readAsBytes().then(ByteData.sublistView));
    }
    await loader.load();
  }
}
