// The one button at the end of a new task: on a phone it is as wide as the page,
// and from 600 wide as wide as its words, at the end. In Civic it was as wide as
// its words on a phone too.
import 'dart:convert';
import 'dart:io';

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

final looks = (jsonDecode(File('../looks.json').readAsStringSync()) as Map).keys
    .cast<String>()
    .toList();

/// Where the button called [label] is, as it is told to a screen reader.
Rect? _button(WidgetTester tester, String label) {
  Rect? found;
  void visit(SemanticsNode node, Matrix4 to) {
    final here = to.multiplied(node.transform ?? Matrix4.identity());
    final data = node.getSemanticsData();
    if (data.flagsCollection.isButton &&
        data.label.toLowerCase() == label.toLowerCase()) {
      found = MatrixUtils.transformRect(here, node.rect);
    }
    node.visitChildren((child) {
      visit(child, here);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
    Matrix4.identity(),
  );
  return found;
}

void main() {
  for (final look in looks) {
    testWidgets('$look: the button of a new task', (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final size in const [
        Size(402, 874),
        Size(834, 1194),
        Size(1440, 900),
      ]) {
        tester.view.physicalSize = size;
        final app = await tester.runAsync(
          () => studies.openStudy(look, const StintLaunch(place: Place.tasks)),
        );
        await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: app!));
        Future<void> rest() async {
          for (var i = 0; i < 6; i++) {
            await tester.pump(const Duration(milliseconds: 400));
          }
        }

        await rest();
        tester
            .widget<StudioScope>(find.byType(StudioScope).first)
            .host
            .currentState!
            .create();
        await rest();
        final at = _button(tester, const StintWords().createTask);
        final where = '${size.width.round()} wide: $at';
        expect(at, isNotNull, reason: where);
        if (size.width >= 600) {
          expect(at!.width, lessThan(240), reason: where);
          expect(at.center.dx, greaterThan(size.width / 2), reason: where);
        } else if (look == 'liquid_glass') {
          // iOS ends a sheet with a check at the end of its bar.
          expect(at!.right, greaterThan(size.width - 40), reason: where);
        } else {
          expect(at!.width, greaterThan(size.width * .85), reason: where);
        }
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  }
}
