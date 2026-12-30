import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The distance between the avatars of a group at which none covers the
/// initials of the one beside it.
///
/// It returns [step], the distance you want, or more if the initials need it.
/// [size] is the diameter without the [ring], and [initials] has the text and
/// style of each avatar that is partly covered.
///
/// If you scale long initials down, return their width from [drawnWidth].
/// [clearance] is the smallest space between the initials and the next avatar.
///
/// ```dart
/// final step = avatarGroupStep(
///   context,
///   step: size * 0.75,
///   size: size,
///   ring: 2,
///   initials: [
///     for (final person in people.take(people.length - 1))
///       (person.initials, letterStyle),
///   ],
/// );
/// ```
///
/// {@category Layout}
double avatarGroupStep(
  BuildContext context, {
  required double step,
  required double size,
  required double ring,
  required Iterable<(String, TextStyle)> initials,
  double Function(double width)? drawnWidth,
  double clearance = 1,
}) {
  final inherited = DefaultTextStyle.of(context).style;
  final bold = MediaQuery.boldTextOf(context);
  var distance = step;
  for (final (letters, style) in initials) {
    // As Text puts its style together.
    var drawn = style.inherit ? inherited.merge(style) : style;
    if (bold) drawn = drawn.merge(const TextStyle(fontWeight: FontWeight.bold));
    final painter = TextPainter(
      text: TextSpan(text: letters, style: drawn),
      // The letters are as wide in either direction.
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final width = drawnWidth?.call(painter.width) ?? painter.width;
    painter.dispose();
    distance = math.max(distance, ring + (size + width) / 2 + clearance);
  }
  return distance;
}
