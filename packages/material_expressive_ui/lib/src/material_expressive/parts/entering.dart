import 'package:flutter/widgets.dart';

/// A panel springing in from its anchor: opacity and scale from
/// [presence], the way a menu enters.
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
