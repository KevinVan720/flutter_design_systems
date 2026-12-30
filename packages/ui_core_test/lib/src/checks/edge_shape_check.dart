part of '../checks.dart';

/// Finds a focus ring, an error border or the colour of a hover or a press whose corners don't fit those of its
/// control, or that is drawn over the round corners of a card.
///
/// A line outside a corner needs a larger radius: [RawCornerBorder.outsetRadius].
///
/// It presses Tab through the page once, and hovers and presses each control. So put controls on the page with a shape
/// that isn't the design system's own, such as a square field and a round button:
///
/// ```dart
/// expect(
///   await tester.runDesignCheck(const DesignEdgeShapeCheck()),
///   hasNoDesignProblems,
/// );
/// ```
@immutable
class DesignEdgeShapeCheck implements DesignCheck {
  /// Creates the check.
  const DesignEdgeShapeCheck({
    this.label = '',
    this.reach = 6,
    this.tolerance = 1,
    this.most = 300,
  });

  /// The name of what is checked, for the messages.
  final String label;

  /// How far a line can be from a control's edge to count as its own, in logical pixels.
  final double reach;

  /// How far a corner's radius can be from the right one, in logical pixels.
  final double tolerance;

  /// How many controls it checks at most.
  final int most;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) async {
    // Fails where there is nothing to check.
    _testedContext(tester, at);
    final focused = FocusManager.instance.primaryFocus;
    if (focused is! FocusScopeNode) focused?.unfocus();
    await _settle(tester, 2);
    final found = <String>{};
    final met = <FocusNode>{};
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    try {
      while (met.length < most) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await _settle(tester, 6);
        final node = FocusManager.instance.primaryFocus;
        final box = node?.context?.findRenderObject();
        if (node == null || node is FocusScopeNode || box is! RenderBox) break;
        if (!met.add(node)) break;
        final place = _global(box);
        final name = _nameOf(_controlRound(box)).replaceAll('\n', ' ');
        final withFocus = await drawnShapes(tester);
        node.unfocus();
        await _settle(tester, 6);
        final rest = await drawnShapes(tester);
        _read(found, "the focus's line on $name", place, rest, withFocus);
        // What is there without the focus: an error's line, a frame.
        _read(found, 'a line on $name', place, [
          for (final shape in rest)
            if (!shape.isLine) shape,
        ], rest);
        await mouse.moveTo(place.center);
        await _settle(tester, 6);
        _read(
          found,
          'what a pointer brings on $name',
          place,
          rest,
          await drawnShapes(tester),
        );
        final finger = await tester.startGesture(place.center);
        await _settle(tester, 6);
        final held = await drawnShapes(tester);
        await finger.cancel();
        _read(found, 'what a finger brings on $name', place, rest, held);
        if (node.context == null) continue;
        await mouse.moveTo(Offset.zero);
        await _settle(tester, 2);
        node.requestFocus();
        await _settle(tester, 2);
      }
    } finally {
      await mouse.removePointer();
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await _settle(tester, 2);
    return DesignReport(
      label,
      found.toList(),
      advisories: [
        if (met.isEmpty) 'Tab reaches no control on the page: nothing was read',
      ],
    );
  }

  // Adds to [found] each outline round a control at [place] that is drawn [now]
  // and wasn't [before], and hasn't the corners of the fill it goes round.
  void _read(
    Set<String> found,
    String what,
    Rect place,
    List<DrawnShape> before,
    List<DrawnShape> now,
  ) {
    final near = place.inflate(64);
    for (final (fill, out) in drawnPastCorners(before, now)) {
      if (!near.contains(fill.box.center)) continue;
      found.add(
        '$what is drawn ${_px(out)} px out of the corner of the panel round it',
      );
    }
    for (final line in now) {
      if (!near.contains(line.box.center)) continue;
      if (before.any(line.isLike)) continue;
      // The fill it goes round: the nearest one.
      DrawnShape? face;
      var away = reach + 0.5;
      for (final shape in now) {
        if (shape.isLine || identical(shape, line)) continue;
        if (!before.any(shape.isLike)) continue;
        final by = shape.outsideOf(line);
        if (by == null || by.abs() >= away) continue;
        away = by.abs();
        face = shape;
      }
      if (face == null) continue;
      final by = face.outsideOf(line)!;
      final half = line.box.shortestSide / 2;
      for (final (i, corner) in const [
        'top left',
        'top right',
        'bottom right',
        'bottom left',
      ].indexed) {
        final own = face.corners[i];
        // A pill is one as far out as in.
        final isPill = own >= face.box.shortestSide / 2 - 0.6;
        final right = isPill
            ? half
            : math.min(half, RawCornerBorder.outsetRadius(own, by));
        final has = line.corners[i];
        if ((has - right).abs() <= tolerance) continue;
        // Inside it may be rounder, as a ring in a list's row is.
        if (by < -0.6 && has > right) continue;
        // On its edge, the corner of the fill may stay under the line: two arcs
        // that begin at one side are √2 − 1 of their radii's difference apart.
        if (by.abs() < 0.6 &&
            (has - right).abs() * (math.sqrt2 - 1) <= line.covers) {
          continue;
        }
        found.add(
          '$what has corners of ${_px(has)} at the $corner, '
          '${by.abs() < 0.6
              ? 'on'
              : by > 0
              ? '${_px(by)} outside'
              : '${_px(-by)} inside'} a shape of ${_px(own)}: '
          '${_px(right)} is right',
        );
        break;
      }
    }
  }
}
