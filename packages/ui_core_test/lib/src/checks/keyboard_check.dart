part of '../checks.dart';

/// Whether each open overlay (a dialog, a sheet, a popover, a command
/// palette) can be used with the on-screen keyboard up.
///
/// A keyboard takes half a phone's screen, and nearly all of one on its
/// side. An overlay that stays where it was leaves its field behind the
/// keyboard, and one that only shrinks can squeeze the field away between its
/// title and its buttons, or run off.
///
/// For each text field in the overlay the check gives it the focus, raises a
/// keyboard [height] high (as the platform tells of one, by the view's
/// `viewInsets`), and reads:
///
/// - **What is typed shows**: the field's line stands whole over the
///   keyboard, cut by nothing: `in a dialog "Rename": a text field "Name"
///   shows 0 of its 24 px over the keyboard while it is typed in`.
/// - **The field keeps the focus** as the keyboard comes up, and is not built
///   anew (its text would be lost): `the text field being typed in loses the
///   focus as the keyboard comes up`.
/// - **The rest is a scroll away**: every other control in the overlay shows
///   whole over the keyboard, or does once it is scrolled to, a list's last
///   row too: `a button "Save" shows 0 of its 40 px over the keyboard once it
///   is scrolled to`. One taller than the scroll view it stands in fills it.
///
/// Then the keyboard goes again. It reads layout boxes and the clips over
/// them, and no pixels. Content that runs off its box fails the test by
/// itself. An overlay without a text field is a problem too: there would be
/// nothing to read. A test sets the window's size, opens the overlay, lets it
/// settle, then:
///
/// ```dart
/// tester.view
///   ..devicePixelRatio = 1
///   ..physicalSize = const Size(320, 568);
/// expect(
///   await tester.runDesignCheck(const DesignKeyboardCheck(height: 260)),
///   hasNoDesignProblems,
/// );
/// ```
@immutable
class DesignKeyboardCheck implements DesignCheck {
  /// A check with a keyboard [height] high.
  const DesignKeyboardCheck({
    this.label = '',
    required this.height,
    this.tolerance = 1,
  }) : assert(height > 0);

  /// What the check's messages call what it checks: the design system, the
  /// screen or the part.
  final String label;

  /// The keyboard's height, in logical pixels: 336 on a phone 402 by 874,
  /// 260 on one 320 by 568, 200 on one on its side.
  final double height;

  /// How far, in logical pixels, a control may be cut.
  final double tolerance;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) async {
    final context = _testedContext(tester, at) as Element;
    final found = <String>{};
    final overlays = _overlaysWithFields(context);
    if (overlays.isEmpty) {
      return DesignReport(label, const ['no open overlay holds a text field']);
    }
    final view = tester.viewOf(
      find.byElementPredicate((element) => identical(element, context)),
    );
    final insets = _copyOf(view.viewInsets);
    final padding = _copyOf(view.padding);
    final ratio = view.devicePixelRatio;
    final screen = Offset.zero & (view.physicalSize / ratio);
    final free = Rect.fromLTRB(
      screen.left,
      screen.top,
      screen.right,
      screen.bottom - height,
    );

    // How much of [box] shows over the keyboard, cut by every clip.
    double shown(RenderBox box, Rect part) {
      if (!box.attached) return 0;
      final rect = _uncut(box, part).intersect(free);
      return rect.width <= 0 ? 0 : math.max(0, rect.height);
    }

    bool whole(RenderBox box) =>
        shown(box, Offset.zero & box.size) >= box.size.height - tolerance;

    var typedIn = false;
    for (final (root, name, fields) in overlays) {
      for (final field in fields) {
        if (!field.mounted) continue;
        field.widget.focusNode.requestFocus();
        await _settle(tester, 4);
        // One that is disabled is not typed in.
        if (!field.mounted || !field.widget.focusNode.hasFocus) continue;
        typedIn = true;
        await _raiseKeyboard(tester, view, height);

        // Built anew, or left: what was typed goes to nobody.
        if (!field.mounted || !field.widget.focusNode.hasFocus) {
          found.add(
            'in $name: the text field being typed in loses the focus as the '
            'keyboard comes up',
          );
          break;
        }
        final line = field.renderEditable;
        final typed = line.maxLines == 1
            ? Offset.zero & line.size
            : line.getLocalRectForCaret(
                field.textEditingValue.selection.isValid
                    ? field.textEditingValue.selection.extent
                    : const TextPosition(offset: 0),
              );
        final said = _fieldNameOf(line, root);
        final seen = shown(line, typed);
        if (seen < typed.height - tolerance) {
          found.add(
            'in $name: $said shows ${_px(seen)} of its '
            '${_px(typed.height)} px over the keyboard while it is typed in',
          );
        }

        // Each control as it stands, then with every list at its end.
        for (final end in [false, true]) {
          if (end) {
            for (final position in _listsIn(context, root)) {
              if (position.maxScrollExtent <= position.pixels) continue;
              position.jumpTo(position.maxScrollExtent);
            }
            await _settle(tester, 2);
          }
          for (final control in _controlsIn(root)) {
            if (!control.attached || whole(control)) continue;
            control.showOnScreen();
            await _settle(tester, 2);
            if (!control.attached || whole(control)) continue;
            // Taller than what it scrolls in: all of that, and enough for a
            // finger.
            final most = shown(control, Offset.zero & control.size);
            final room = math.min(free.height, _roomRound(control, root));
            if (most >= math.max(24, room - tolerance)) continue;
            found.add(
              'in $name: ${_nameOf(control)} shows ${_px(most)} of its '
              '${_px(control.size.height)} px over the keyboard once it is '
              'scrolled to',
            );
          }
        }

        view
          ..viewInsets = insets
          ..padding = padding;
        await _settle(tester, 12);
      }
    }
    if (!typedIn) {
      return DesignReport(label, const [
        'no text field in the open overlay takes the focus',
      ]);
    }
    return DesignReport(label, found.toList());
  }

  // The overlays open in the app [context] is in, each with its name and its
  // text fields, those that hold one: a popover's box, a dialog's page.
  static List<(RenderBox, String, List<EditableTextState>)> _overlaysWithFields(
    Element context,
  ) {
    final roots = <RenderBox, String>{};
    final fields = <EditableTextState>[];
    void visit(Element e) {
      final widget = e.widget;
      if (widget is OverlayPortal) {
        final own = e.renderObject;
        if (own is RenderBox && own.attached && own.hasSize && _isShown(own)) {
          if (_overlayChildOf(e, own) case final root? when root.hasSize) {
            roots[root] = 'an overlay from ${_nameOf(own)}';
          }
        }
      } else if (widget is PageStorage) {
        final route = ModalRoute.of(e);
        if (route is PopupRoute && route.isCurrent) {
          final root = _firstBox(e);
          if (root != null && root.attached && root.hasSize) {
            final kind = route is RawDialogRoute ? 'a dialog' : 'a popup';
            roots.putIfAbsent(root, () => '$kind${_wordsOf(root)}');
          }
        }
      }
      if (e is StatefulElement && e.state is EditableTextState) {
        final state = e.state as EditableTextState;
        if (_isShown(state.renderEditable)) fields.add(state);
      }
      e.visitChildren(visit);
    }

    var top = context;
    top.visitAncestorElements((up) {
      top = up;
      return true;
    });
    visit(top);
    // A field stands in the innermost of them.
    final held = <RenderBox, List<EditableTextState>>{};
    for (final field in fields) {
      for (
        RenderObject? up = field.renderEditable;
        up != null;
        up = up.parent
      ) {
        if (!roots.containsKey(up)) continue;
        (held[up as RenderBox] ??= []).add(field);
        break;
      }
    }
    return [
      for (final MapEntry(key: root, value: fields) in held.entries)
        (root, roots[root]!, fields),
    ];
  }

  // The scroll positions of what scrolls up and down under [root].
  static List<ScrollPosition> _listsIn(Element context, RenderBox root) {
    final found = <ScrollPosition>[];
    void visit(Element e) {
      if (e is StatefulElement && e.state is ScrollableState) {
        final position = (e.state as ScrollableState).position;
        final box = e.renderObject;
        if (box != null &&
            position.axis == Axis.vertical &&
            position.hasContentDimensions &&
            e.findAncestorStateOfType<EditableTextState>() == null &&
            _holds(root, box)) {
          found.add(position);
        }
      }
      e.visitChildren(visit);
    }

    var top = context;
    top.visitAncestorElements((up) {
      top = up;
      return true;
    });
    visit(top);
    return found;
  }

  // The height of the lowest scroll view [control] stands in, under [root].
  static double _roomRound(RenderBox control, RenderBox root) {
    var room = double.infinity;
    for (
      RenderObject? up = control.parent;
      up != null && !identical(up, root);
      up = up.parent
    ) {
      if (up is RenderAbstractViewport && up is RenderBox) {
        room = math.min(room, (up as RenderBox).size.height);
      }
    }
    return room;
  }

  // The controls shown under [root], the outermost of each; not its text
  // fields, each read while it is typed in.
  static List<RenderBox> _controlsIn(RenderBox root) {
    final found = <RenderBox>[];
    void visit(RenderObject n) {
      if (n is RenderEditable) return;
      if (n is RenderBox && n.hasSize && !n.size.isEmpty && _isControl(n)) {
        if (!_isField(n)) return found.add(n);
      }
      _visitShown(n, visit);
    }

    if (root.attached) _visitShown(root, visit);
    return found;
  }

  // Whether [control] is a text field: one that says so, or with a line to
  // type in.
  static bool _isField(RenderObject control) {
    if (control is RenderEditable ||
        control is RenderSemanticsAnnotations &&
            control.properties.textField == true) {
      return true;
    }
    var found = false;
    control.visitChildren((child) => found = found || _isField(child));
    return found;
  }

  // What [line]'s field is called: the control that holds it.
  static String _fieldNameOf(RenderEditable line, RenderBox root) {
    RenderBox named = line;
    for (
      RenderObject? up = line;
      up != null && !identical(up, root);
      up = up.parent
    ) {
      if (up is RenderBox && _isControl(up)) named = up;
    }
    return _nameOf(named);
  }
}

// [part] of [box] on the screen, cut by every clip above it.
Rect _uncut(RenderBox box, Rect part) {
  var rect = part;
  RenderObject child = box;
  for (var up = box.parent; up != null && up is! RenderView; up = up.parent) {
    final to = Matrix4.identity();
    up.applyPaintTransform(child, to);
    rect = MatrixUtils.transformRect(to, rect);
    final clip = up.describeApproximatePaintClip(child);
    if (clip != null) rect = rect.intersect(clip);
    if (rect.width <= 0 || rect.height <= 0) return Rect.zero;
    child = up;
  }
  return rect;
}

// Raises a keyboard [height] high in [view] in a quarter of a second, as a
// phone's comes up, and lets the app settle.
Future<void> _raiseKeyboard(
  WidgetTester tester,
  TestFlutterView view,
  double height,
) async {
  final padding = _copyOf(view.padding);
  for (var i = 1; i <= 10; i++) {
    final up = height * view.devicePixelRatio * i / 10;
    view
      ..viewInsets = FakeViewPadding(bottom: up)
      ..padding = FakeViewPadding(
        left: padding.left,
        top: padding.top,
        right: padding.right,
        bottom: math.max(0, padding.bottom - up),
      );
    await tester.pump(const Duration(milliseconds: 25));
  }
  await _settle(tester, 12);
}

FakeViewPadding _copyOf(FakeViewPadding padding) => FakeViewPadding(
  left: padding.left,
  top: padding.top,
  right: padding.right,
  bottom: padding.bottom,
);

Future<void> _settle(WidgetTester tester, int frames) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
