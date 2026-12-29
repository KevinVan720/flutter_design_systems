part of '../checks.dart';

/// Whether each control of a page shows that it has the keyboard's focus, with a
/// mark that is whole.
///
/// Whoever has only a keyboard finds their place on a page by that mark alone. Two
/// faults are easy to miss, as a mark can be right on one colour and wrong on
/// another:
///
/// - **It can't be seen**: a ring under the picture it goes round, a black ring on
///   the black plate of a chosen row, a hairline that turns a little darker. The
///   check asks for a line [line] thick along the control's shorter side (48 long
///   at most, for a large card), or for as much of another colour, in [contrast]
///   to 1 against the same place without the focus: `a button "Maya Reed" hardly
///   shows that it has the focus (a line 0.4 px thick along its shorter side, in
///   3 to 1; 2 is asked for)`.
/// - **It is cut**: a ring that stands out alike round a control, and not at one
///   side, where the list or the page ends or the next row lies over it: `the
///   focus's mark on a button "Send the list" is cut at its top (0 of 4 px)`. A
///   mark that differs from side to side by itself, a line under a control or a
///   shadow, isn't told as one.
///
/// It goes through the page with Tab, one round, and reads the pixels round each
/// control with the focus and without. So a page shows it what is on it: put
/// chosen, coloured and dark parts there too, and the first and the last row of a
/// list. A test pumps the page in light mode and in dark mode, and for each:
///
/// ```dart
/// expect(
///   await tester.runDesignCheck(const DesignFocusMarkCheck()),
///   hasNoDesignProblems,
/// );
/// ```
///
/// [DesignTabRoundCheck] reads whether Tab comes round and what has the focus is
/// in view.
@immutable
class DesignFocusMarkCheck implements DesignCheck {
  /// A check of the page on the screen.
  const DesignFocusMarkCheck({
    this.label = '',
    this.line = 2,
    this.contrast = 3,
    this.most = 300,
  });

  /// What the check's messages call what it checks: the design system, the
  /// screen or the part.
  final String label;

  /// How thick a line along a control's shorter side the mark is worth at least,
  /// in logical pixels.
  final double line;

  /// The contrast, to 1, between a pixel of the mark and the same one without the
  /// focus.
  final double contrast;

  /// The most controls it reads.
  final int most;

  // How far round a control its mark is looked for.
  static const double _round = 14;

  // The same for a field, whose words have the focus: its frame goes round its
  // icons and its keys too.
  static const double _roundField = 64;

  // The longest line it asks for: marks at a large card's corners are seen as
  // well as those at a button's, and so is a ring round a slider's knob.
  static const double _longest = 48;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) async {
    final window = _global(
      _testedContext(tester, at).findRenderObject()! as RenderBox,
    );
    final focused = FocusManager.instance.primaryFocus;
    if (focused is! FocusScopeNode) focused?.unfocus();
    await _settle(tester, 2);
    final found = <String>{};
    final met = <FocusNode>{};
    while (met.length < most) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _settle(tester, 6);
      final node = FocusManager.instance.primaryFocus;
      final box = node?.context?.findRenderObject();
      if (node == null || node is FocusScopeNode || box is! RenderBox) break;
      if (!met.add(node)) break;
      final place = _global(box);
      final isField = _semanticsOf(box).entry;
      final area = place
          .inflate(isField ? _roundField : _round)
          .intersect(window);
      if (area.width < 1 || area.height < 1) continue;
      final name = _nameOf(_controlRound(box));
      final clip = _clipOf(box, throughScrolls: true) ?? window;
      final marked = await _read(tester, area);
      node.unfocus();
      await _settle(tester, 6);
      final plain = await _read(tester, area);
      if (node.context == null) continue;
      node.requestFocus();
      await _settle(tester, 2);
      final worth = marked.changedFrom(plain, contrast);
      final reach = marked.reachPast(place.shift(-area.topLeft), plain, _seen);
      final thick =
          worth / math.min(_longest, math.min(place.width, place.height));
      if (thick < line) {
        found.add(
          '$name hardly shows that it has the focus (a line '
          '${_px(thick)} px thick along its shorter side, in ${_px(contrast)} '
          'to 1; ${_px(line)} is asked for)',
        );
        continue;
      }
      for (final (side, shown, whole) in _cut(
        reach,
        place,
        clip,
        isWhole: !isField,
      )) {
        found.add(
          'the focus\'s mark on $name is cut at its $side (${_px(shown)} of '
          '${_px(whole)} px)',
        );
      }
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

  // The pixels of [area] of the screen, two for each logical one.
  static Future<DrawnPixels> _read(WidgetTester tester, Rect area) async {
    final view = tester.binding.renderViews.first;
    final ratio = view.flutterView.devicePixelRatio;
    final layer = view.debugLayer! as OffsetLayer;
    final pixels = await tester.runAsync(
      () => DrawnPixels.ofLayer(
        layer,
        Rect.fromPoints(area.topLeft * ratio, area.bottomRight * ratio),
        scale: _dots / ratio,
        ratio: _dots,
      ),
    );
    return pixels!;
  }

  static const double _dots = 2;

  // What of a mark is told from what is round it, a glow's edge too.
  static const double _seen = 1.3;

  // The sides at which a mark that stands out of [place] alike is cut, by how far
  // it [reach]es out at each, with how far elsewhere: one side where the other
  // three are alike round a control that [isWhole], or those at which [clip] ends
  // within its reach.
  static List<(String, double, double)> _cut(
    List<double?> reach,
    Rect place,
    Rect clip, {
    required bool isWhole,
  }) {
    final sides = [
      ('top', reach[0], place.top - clip.top),
      ('foot', reach[1], clip.bottom - place.bottom),
      ('left', reach[2], place.left - clip.left),
      ('right', reach[3], clip.right - place.right),
    ];
    final whole = reach.fold(0.0, (most, it) => math.max(most, it ?? 0));
    if (whole < 1.5) return const [];
    // One that stays well inside at a side is whole there, round a part of the
    // control.
    if (sides.any((side) => (side.$2 ?? 0) < -1)) return const [];
    final less = [
      for (final (name, shown, room) in sides)
        if ((shown ?? 0) < whole - 1) (name, math.max(0.0, shown ?? 0), room),
    ];
    final isCut =
        less.length == 1 && isWhole ||
        less.length <= 2 && less.every((side) => side.$3 < whole - 0.5);
    return [
      if (isCut)
        for (final (name, shown, _) in less) (name, shown, whole),
    ];
  }
}
