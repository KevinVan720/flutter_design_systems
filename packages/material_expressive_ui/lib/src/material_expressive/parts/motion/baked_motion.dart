/// Makes the motion of a theme from its values.
library;

import 'package:flutter/widgets.dart';

import '../../motion.dart';
import '../../theme.dart';
import '../themes/baked_theme.dart';
import '../../internal/tokens/expressive_motion_tokens.g.dart';
import '../../internal/tokens/standard_motion_tokens.g.dart';
import '../../internal/tokens/token_types.g.dart';

/// The motion of a theme.
@immutable
class ExpressiveBakedMotion {
  /// The motion with this [scheme].
  const ExpressiveBakedMotion({required this.scheme});

  /// The name of the scheme: `expressive` or `standard`.
  final String scheme;
}

/// The motion of a theme.
ExpressiveMotion expressiveResolveMotion(
  ExpressiveBakedTheme baked,
  Brightness brightness,
) => ExpressiveMotion(
  scheme: ExpressiveMotionScheme.values.byName(baked.motion.scheme),
);

/// The spring for [key] in a [scheme].
ExpressiveSpringSpec expressiveSpringTokenOf(
  ExpressiveMotionScheme scheme,
  ExpressiveMotionKey key,
) => switch (scheme) {
  ExpressiveMotionScheme.expressive => ExpressiveMotionTokens.of(key),
  ExpressiveMotionScheme.standard => ExpressiveStandardMotionTokens.of(key),
  ExpressiveMotionScheme.none => _snap,
};

/// A spring that is so fast that nothing moves.
const ExpressiveSpringSpec _snap = ExpressiveSpringSpec(
  dampingRatio: 1,
  stiffness: 1000000,
);

/// Whether [key] is for a place, size or shape; the others are for colours and
/// opacity.
bool expressiveIsSpatialKey(ExpressiveMotionKey key) => switch (key) {
  ExpressiveMotionKey.fastSpatial ||
  ExpressiveMotionKey.defaultSpatial ||
  ExpressiveMotionKey.slowSpatial => true,
  ExpressiveMotionKey.fastEffects ||
  ExpressiveMotionKey.defaultEffects ||
  ExpressiveMotionKey.slowEffects => false,
};
