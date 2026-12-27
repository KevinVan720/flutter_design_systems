/// Tests a design system runs on its avatar group: a row of avatars that lie
/// over each other, with initials in them and a count of the rest ("+2") at the end.
///
/// The next avatar must not cover a letter of the one before it, at any of the
/// group's sizes and at any text size, and nothing may be cut at the group's
/// edge.
///
/// ```dart
/// testAvatarGroup(
///   app: (child) => PlannerApp(home: child),
///   group: (people, size) => PlannerAvatarGroup(
///     max: people.length - 2,
///     size: size,
///     children: [
///       for (final person in people) PlannerAvatar(name: person.name),
///     ],
///   ),
/// );
/// ```
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// A person of a tested group: a name, and its initials for a group that takes
/// them.
typedef AvatarGroupPerson = ({String name, String initials});

/// Whom a tested group shows: the narrowest and the widest initials beside each
/// other, and two more to count.
const List<AvatarGroupPerson> avatarGroupPeople = [
  (name: 'Maya Reed', initials: 'MR'),
  (name: 'Inez Lund', initials: 'IL'),
  (name: 'Wim Maas', initials: 'WM'),
  (name: 'Sam Okafor', initials: 'SO'),
  (name: 'Noor Haddad', initials: 'NH'),
  (name: 'Kit Young', initials: 'KY'),
  (name: 'Ada Brook', initials: 'AB'),
];

/// Tests that every letter of an avatar group stays whole.
///
/// [app] puts a widget into the design system's app, and [group] makes its group
/// of the people it is given, five of them shown and two counted, each avatar
/// `size` wide. Load the design system's fonts first: the test's own font has
/// letters far wider than real ones.
///
/// Each of [sizes] is tested at each of [textScales], in both directions:
///
/// * the letters of an avatar end at least [clearance] before the one that lies
///   over it, its ring included;
/// * the letters stand inside their own avatar, and a count reads "+2" in both
///   directions;
/// * all avatars are one size, and none reaches out of the group.
///
/// And the group is as wide as it asks for: in an [IntrinsicWidth] it keeps to
/// one line.
void testAvatarGroup({
  required Widget Function(Widget child) app,
  required Widget Function(List<AvatarGroupPerson> people, double size) group,
  List<double> sizes = const [24, 32, 40],
  List<double> textScales = const [1, 1.3, 2],
  double clearance = 1,
}) {
  for (final size in sizes) {
    testWidgets('an avatar group of ${size.round()} keeps its letters whole', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1200, 400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final scale in textScales) {
        for (final direction in TextDirection.values) {
          await tester.pumpWidget(
            app(
              Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(scale)),
                  child: Directionality(
                    textDirection: direction,
                    child: Center(
                      child: KeyedSubtree(
                        key: _group,
                        child: group(avatarGroupPeople, size),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final wrong = _faults(
            tester.renderObject<RenderBox>(find.byKey(_group)),
            clearance,
          );
          expect(
            wrong,
            isEmpty,
            reason:
                'text at ${(scale * 100).round()} %, '
                '${direction == TextDirection.rtl ? 'right to left' : 'left to right'}',
          );
        }
      }
    });
  }

  testWidgets('an avatar group is as wide as it asks for', (tester) async {
    Future<Size> size(Widget Function(Widget child) round) async {
      await tester.pumpWidget(
        app(
          Center(
            child: round(
              KeyedSubtree(
                key: _group,
                child: group(avatarGroupPeople, sizes.first),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byKey(_group));
    }

    final free = await size((child) => child);
    expect(await size((child) => IntrinsicWidth(child: child)), free);
  });
}

const _group = ValueKey('the tested avatar group');

typedef _Face = ({Rect box, Rect letters, String text, bool backwards});

// What is wrong in the group drawn in [group]: nothing when every letter stands
// free.
List<String> _faults(RenderBox group, double clearance) {
  final row = _rowIn(group);
  if (row == null) return ['no row of faces found'];
  final faces = <_Face>[];
  row.visitChildren((child) {
    final letters = _lettersIn(child, group);
    if (letters == null) return;
    faces.add((
      box: _boxOf(child as RenderBox, group),
      letters: letters.$2,
      text: letters.$1,
      backwards: letters.$3,
    ));
  });
  if (faces.length < 6) {
    return [
      '${faces.length} faces with letters found, five and a count expected',
    ];
  }
  final wrong = <String>[];
  final bounds = (Offset.zero & group.size).inflate(0.51);
  for (final (i, face) in faces.indexed) {
    final (:box, :letters, :text, :backwards) = face;
    if (backwards) wrong.add('"$text" is drawn with its sign behind it');
    if (!bounds.contains(box.topLeft) || !bounds.contains(box.bottomRight)) {
      wrong.add('"$text" reaches out of the group: $box in ${group.size}');
    }
    if ((box.height - faces.first.box.height).abs() > 0.51) {
      wrong.add(
        '"$text" is ${_px(box.height)} tall, '
        '"${faces.first.text}" ${_px(faces.first.box.height)}',
      );
    }
    final reach = Offset(letters.width / 2, letters.height / 2).distance;
    if (reach > math.min(box.width, box.height) / 2) {
      wrong.add('"$text" does not fit into its face');
    }
    // What is drawn later lies on top.
    for (final over in faces.skip(i + 1)) {
      final free = math.max(
        over.box.left - letters.right,
        letters.left - over.box.right,
      );
      if (free < clearance - 0.01) {
        wrong.add(
          '"${over.text}" lies ${_px(-free)} over the letters of "$text"',
        );
      }
    }
  }
  return wrong;
}

String _px(double value) => value.toStringAsFixed(1);

// The first box that lays out a row of its own: the faces' parent.
RenderObject? _rowIn(RenderObject object) {
  if (object is RenderStack && object.childCount > 2) return object;
  if (object is RenderFlex && object.childCount > 2) return object;
  if (object is RenderWrap && object.childCount > 2) return object;
  RenderObject? found;
  object.visitChildren((child) => found ??= _rowIn(child));
  return found;
}

// How far everything in [face] reaches, in [group].
Rect _boxOf(RenderBox face, RenderBox group) {
  var all = MatrixUtils.transformRect(
    face.getTransformTo(group),
    Offset.zero & face.size,
  );
  void visit(RenderObject object) {
    if (object is RenderParagraph) return;
    if (object is RenderBox && object.hasSize) {
      all = all.expandToInclude(
        MatrixUtils.transformRect(
          object.getTransformTo(group),
          Offset.zero & object.size,
        ),
      );
    }
    object.visitChildren(visit);
  }

  visit(face);
  return all;
}

// The letters drawn in [face], and where they stand in [group]: as wide as they
// advance, as tall as a capital.
(String, Rect, bool)? _lettersIn(RenderObject face, RenderBox group) {
  (String, Rect, bool)? found;
  void visit(RenderObject object) {
    if (found != null) return;
    if (object is RenderParagraph) {
      final text = object.text.toPlainText();
      final boxes = object.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: text.length),
      );
      if (boxes.isEmpty) return;
      var line = boxes
          .map((box) => box.toRect())
          .reduce((a, b) => a.expandToInclude(b));
      // Letter spacing is laid out half before and half after a letter, and the
      // boxes begin behind the first half: back into the line.
      final past = line.right - object.size.width;
      if (past > 0 && line.width <= object.size.width + 0.1) {
        line = line.shift(Offset(-past, 0));
      }
      final size = object.textScaler.scale(object.text.style?.fontSize ?? 14);
      double leftOf(int at) => object
          .getBoxesForSelection(
            TextSelection(baseOffset: at, extentOffset: at + 1),
          )
          .fold(double.infinity, (left, box) => math.min(left, box.left));
      final plus = text.indexOf('+');
      found = (
        text,
        MatrixUtils.transformRect(
          object.getTransformTo(group),
          Rect.fromCenter(
            center: line.center,
            width: line.width,
            height: math.min(line.height, size * 0.7),
          ),
        ),
        plus >= 0 &&
            plus < text.length - 1 &&
            leftOf(plus) > leftOf(text.length - 1),
      );
      return;
    }
    object.visitChildren(visit);
  }

  visit(face);
  return found;
}
