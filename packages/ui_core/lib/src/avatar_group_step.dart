import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// How far it is from one avatar of a group to the next, so that no letter of a
/// name lies under the avatar beside it.
///
/// Avatars overlap as much as the design likes: [step] is that distance, from
/// the start of one to the start of the next. Where the initials of an avatar
/// are too wide for it, the avatars stand farther apart, up to where the ring of
/// the one on top ends [clearance] short of the letters. One distance serves the
/// whole row, and the widest initials decide it, so the avatars stay evenly
/// apart.
///
/// [size] is an avatar's diameter (or side) without its ring, and [ring] how
/// wide the ring is round it, 0 for none. [initials] are the letters of every
/// avatar that another one covers, each with the style its [Text] is given, its
/// font size as drawn: an avatar with a picture has none, and neither has the
/// one on top. A design that scales letters down to fit says with [drawnWidth]
/// how wide letters of a given width come out.
///
/// It serves a group whose first avatar is on top as well as one whose last is:
/// the letters stand in the middle, so both sides are as far from them.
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
