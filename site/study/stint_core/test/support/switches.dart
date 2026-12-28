import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'screen.dart';

/// A word, a sign or a field on the page: where it stands, what draws it, and the
/// list it scrolls in.
typedef _Thing = (Rect place, Element element, RenderObject? list);

// What the page shows, by its words. What belongs to a page, in a pane of its own
// at the end, is none of its head's.
Map<String, List<_Thing>> _drawn(WidgetTester tester) {
  final all = <String, List<_Thing>>{};
  void add(
    String said,
    RenderBox box,
    Element element,
    Rect shown,
    RenderObject? list,
  ) {
    final place = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    if (shown.overlaps(place)) (all[said] ??= []).add((place, element, list));
  }

  void visit(Element element, Rect shown, RenderObject? list) {
    if (element.widget case StintPane(kind: StintPaneKind.side)) return;
    if (element is RenderObjectElement) {
      switch (element.renderObject) {
        case final RenderAbstractViewport view:
          final box = view as RenderBox;
          if (!box.hasSize) return;
          shown = shown.intersect(
            MatrixUtils.transformRect(
              box.getTransformTo(null),
              Offset.zero & box.size,
            ),
          );
          list = box;
        case final RenderParagraph text when text.hasSize:
          final said = text.text.toPlainText().trim();
          if (said.isNotEmpty) add(said, text, element, shown, list);
        case final RenderEditable field when field.hasSize:
          add('the field', field, element, shown, list);
        case _:
      }
    }
    element.debugVisitOnstageChildren((child) => visit(child, shown, list));
  }

  final body = find.byWidgetPredicate(
    (pane) => pane is StintPane && pane.kind == StintPaneKind.body,
  );
  final from = body.evaluate().isEmpty
      ? tester.binding.rootElement!
      : body.evaluate().last;
  from.debugVisitOnstageChildren(
    (child) => visit(child, Offset.zero & tester.view.physicalSize, null),
  );
  return all;
}

// The nearest element round all of [elements].
Element? _round(List<Element> elements) {
  List<Element> over(Element element) {
    final all = <Element>[element];
    element.visitAncestorElements((up) {
      all.add(up);
      return true;
    });
    return all;
  }

  if (elements.length < 2) return null;
  final others = [
    for (final element in elements.skip(1)) over(element).toSet(),
  ];
  return over(elements.first)
      .where((up) => others.every((all) => all.contains(up)))
      .firstOrNull;
}

Rect _whole(Iterable<Rect> places) =>
    places.reduce((a, b) => a.expandToInclude(b));

double _apart(Rect a, Rect b) => [
  (a.left - b.left).abs(),
  (a.top - b.top).abs(),
  (a.width - b.width).abs(),
].reduce((a, b) => a > b ? a : b);

// A time or a count, which goes on by itself.
final _figure = RegExp(r'^[\d\s.,:/+%hm–-]+$');

/// A switch between the views of a page changes what stands under it, and nothing
/// else: from the press to the end, in every frame, the title of the page, its
/// keys, its search and the switch itself keep their place and their width, and
/// the switch stays the one it was, so that its mark goes from name to name. Both
/// ways, on a computer, a tablet and a phone.
///
/// [unless] holds what a look does otherwise on purpose: a piece of the line that
/// says it, and the reason.
void checkSwitches(
  StudioTester studio, {
  Map<String, String> unless = const {},
}) {
  const w = StintWords();
  Pattern tab(String name) => RegExp('^${RegExp.escape(name)}(\$|[,،]|\n)');
  for (final (width, height) in [
    (1440.0, 1000.0),
    (834.0, 1194.0),
    (402.0, 874.0),
  ]) {
    testWidgets('a switch changes only what stands under it at '
        '${width.round()}', (tester) async {
      await mouseOn(tester, width);
      final faults = <String>{};
      for (final (page, query, all) in [
        ('Tasks', 'tasks', [w.arrangementName(Arrangement.board), w.list]),
        ('Projects', 'projects', [w.projects, w.team]),
        ('Time', 'time', [w.timesheet, w.report]),
        ('a chat', 'chat&id=noor', [w.chat, w.aboutIt]),
        (
          'a project',
          'project&id=guide',
          [w.talk, w.tasks, w.files, w.aboutIt],
        ),
      ]) {
        await studio.open(tester, 'page=$query', width: width, height: height);
        final body = find.byWidgetPredicate(
          (pane) => pane is StintPane && pane.kind == StintPaneKind.body,
        );
        // The list at the side has some of these names, too.
        List<SemanticsNode> keysOf(String name) {
          final room = body.evaluate().isEmpty
              ? Offset.zero & tester.view.physicalSize
              : tester.getRect(body.last);
          return [
            for (final node in control(tab(name)).evaluate())
              if (room.contains(placeOf(node).center) &&
                  placeOf(node).height <= 64)
                node,
          ]..sort((a, b) => placeOf(a).top.compareTo(placeOf(b).top));
        }

        final views = [
          for (final name in all)
            if (keysOf(name).isNotEmpty) name,
        ];
        // So has a bar of places over the page: the switch has all of them on one
        // line.
        Map<String, SemanticsNode> theSwitch() {
          final found = [for (final name in views) keysOf(name)];
          bool onLine(SemanticsNode node, SemanticsNode other) =>
              (placeOf(other).center.dy - placeOf(node).center.dy).abs() < 12;
          for (final first in found.first) {
            final line = [
              for (final nodes in found)
                nodes.where((node) => onLine(node, first)).firstOrNull,
            ];
            if (line.every((node) => node != null)) {
              return {for (final (i, node) in line.indexed) views[i]: node!};
            }
          }
          return const {};
        }

        if (views.length < 2 || theSwitch().isEmpty) continue;
        for (final to in [...views.skip(1), views.first]) {
          void found(String fault) {
            final whole = '$page, to "$to": $fault';
            if (!unless.keys.any(whole.contains)) faults.add(whole);
          }

          final node = theSwitch()[to]!, place = placeOf(node);
          final keys = theSwitch().map(
            (name, key) => MapEntry(name, placeOf(key)),
          );
          bool inSwitch(String said, Rect at) =>
              views.any(
                (name) => said.toLowerCase().startsWith(name.toLowerCase()),
              ) &&
              (at.center.dy - place.center.dy).abs() < 12;
          final drawn = _drawn(tester);
          final names = [
            for (final name in views)
              // Some looks draw it in capitals.
              for (final said in {name, name.toUpperCase()})
                for (final (at, element, list)
                    in drawn[said] ?? const <_Thing>[])
                  if (keys[name]!.inflate(1).contains(at.center))
                    (element, list),
          ];
          final switched = _round([for (final (element, _) in names) element]);
          // What stands over the switch and beside it, and doesn't scroll by
          // itself: a talk may have gone on under the head.
          final before = {
            for (final MapEntry(key: said, value: things) in drawn.entries)
              if (!_figure.hasMatch(said))
                for (final (at, _, list) in things)
                  if (at.center.dy < place.bottom &&
                      !inSwitch(said, at) &&
                      (list == null || names.any((name) => name.$2 == list)))
                    (said, at),
          };
          tester.semantics.tap(
            find.semantics.byPredicate((other) => other == node),
          );
          for (var frame = 0; frame < 45; frame++) {
            await tester.pump(const Duration(milliseconds: 16));
            final now = _drawn(tester);
            for (final (said, was) in before) {
              final off = [
                for (final (at, _, _) in now[said] ?? const <_Thing>[])
                  _apart(at, was),
              ];
              if (off.isEmpty) {
                found('"$said" is gone');
              } else if (off.every((by) => by > 1)) {
                found('"$said" moves');
              }
            }
            final there = theSwitch().map(
              (name, key) => MapEntry(name, placeOf(key)),
            );
            if (there.isEmpty) {
              found('the switch is gone');
              continue;
            }
            if (_apart(_whole(there.values), _whole(keys.values)) > 1) {
              found('the switch changes its width');
            }
            for (final MapEntry(key: name, value: was) in keys.entries) {
              if (_apart(there[name]!, was) > 1) {
                found('"$name" of the switch moves');
              }
            }
          }
          if (switched != null && !switched.mounted) {
            found('the switch is made anew');
          }
          await settle(tester);
        }
      }
      expect(faults, isEmpty, reason: faults.join('\n'));
    }, variant: deviceAt(width));
  }
}
