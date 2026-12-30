import 'package:flutter/widgets.dart';

/// [child] as it appears, such as a menu.
Widget expressiveEntering(Animation<double> presence, Widget child) =>
    AnimatedBuilder(
      animation: presence,
      child: child,
      builder: (context, child) {
        final value = presence.value.clamp(0.0, 1.0);
        return Opacity(
          opacity: value,
          child: Transform.scale(
            scale: 0.92 + 0.08 * value,
            alignment: Alignment.topCenter,
            child: child,
          ),
        );
      },
    );
