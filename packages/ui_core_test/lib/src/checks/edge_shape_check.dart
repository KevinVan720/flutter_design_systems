part of '../checks.dart';

/// Whether what a control draws at its edge has the control's own shape: a focus
/// ring, an error's line, the colour under a pointer or a finger.
///
/// A control takes its shape from its style, or from the design system's corners.
/// A ring that is drawn with the design system's corners round a control that has
/// others of its own is square round a round field, or round round a square one.
/// The check names it, by corner: `the focus's line on a text field "Search" has
/// corners of 0 at the top left, 2 outside a shape of 8: 10 is right`.
///
/// **What is right outside a corner:** [RawCornerBorder.outsetRadius]. A line that
/// runs 2 outside a corner of 8 has 10; round a corner smaller than its distance
/// it has less than the two together, and round a square corner none. Inside, it is
/// the corner less the distance, or rounder, as a design system may draw the ring
/// in a list's row.
///
/// What a pointer, a finger or the focus brings in a card or a list has to stay in
/// its corners, too: `what a pointer brings on a button "Delivery" is drawn 4 px
/// out of the corner of the panel round it`.
///
/// It goes through the page with Tab, one round, and reads what is drawn as a
/// control has the focus, as a mouse rests on it and as a finger is on it, and an
/// outline that is there without any of them, such as an error's. It reads
/// outlines, not pixels, and compares those alone that go round one middle at one
/// distance, up to [reach]. So put controls on the page with a shape that is not
/// the design system's own: a square field, a round button, one with a cut corner.
/// A test pumps the page, then:
///
/// ```dart
/// expect(
///   await tester.runDesignCheck(const DesignEdgeShapeCheck()),
///   hasNoDesignProblems,
/// );
/// ```
@immutable
class DesignEdgeShapeCheck implements DesignCheck {
  /// A check of the page on the screen.
  const DesignEdgeShapeCheck({
    this.label = '',
    this.reach = 6,
    this.tolerance = 1,
    this.most = 300,
  });

  /// What the check's messages call what it checks: the design system, the
  /// screen or the part.
  final String label;

  /// The furthest a line may run from a control's edge to be told as its own.
  final double reach;

  /// How far a corner's radius may be from the right one.
  final double tolerance;

  /// The most controls it reads.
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
