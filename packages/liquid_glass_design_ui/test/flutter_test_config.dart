import 'dart:async';

import 'package:liquid_glass_design_ui/src/programs.dart';
import 'package:ui_core_test/text_actions.dart';

/// In the tests of this package its shaders have another path than in an app.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  GlassPrograms.folder = 'shaders';
  answerTextActions();
  await testMain();
}
