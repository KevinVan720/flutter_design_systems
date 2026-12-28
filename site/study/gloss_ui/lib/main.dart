import 'package:flutter/widgets.dart';
import 'package:stint_core/stint_core.dart';

import 'fonts.dart' deferred as fonts;
import 'stint_gloss.dart' deferred as study;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final launch = StintLaunch.fromUri(Uri.base);
  if (launch.semantics) WidgetsBinding.instance.ensureSemantics();
  await Future.wait([study.loadLibrary(), fonts.loadLibrary()]);
  await fonts.loadGlossSiteFonts(asset: 'assets/IBMPlexSans.ttf');
  runApp(await study.openStintGloss(launch));
}
