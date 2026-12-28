import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// A page's bar of [ground] that stands under a phone's status bar: the phone's
/// signs are light on a dark bar and dark on a light one, whatever the page
/// under the bar is.
class StintUnderSigns extends StatelessWidget {
  const StintUnderSigns({super.key, required this.ground, required this.child});

  final Color ground;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: ground.computeLuminance() > .18
        ? SystemUiOverlayStyle.dark
        : SystemUiOverlayStyle.light,
    child: child,
  );
}
