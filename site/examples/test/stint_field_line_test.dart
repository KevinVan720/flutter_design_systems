// What one writes in a chat stands on one line with the button beside it, where Stint
// draws the field itself: both have one middle, in letters of the usual size and of
// twice that. A package's own field is held to it by the package's tests.
import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import '../../study/stint_core/test/support/screen.dart';

void main() {
  for (final look in const [
    'appliance',
    'brutal',
    'civic',
    'clay',
    'comic',
    'cupertino',
    'gloss',
    'hologram',
    'keycap',
    'lacquer',
    'material',
    'material_expressive',
    'neumorphism',
    'northern_lights',
    'pixel_art',
    'polariscope',
    'retro_desktop',
    'sketch',
    'studio',
    'weui',
  ]) {
    for (final (size, letters) in const [
      (Size(402, 874), 1.0),
      (Size(402, 874), 2.0),
      (Size(1440, 900), 1.0),
      (Size(1440, 900), 2.0),
    ]) {
      testWidgets(
        '$look at ${size.width.round()}, letters $letters times as large',
        (tester) async {
          tester.view
            ..physicalSize = size
            ..devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = letters;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final heardIt = tester.ensureSemantics();
          final app = await tester.runAsync(
            () =>
                studies.openStudy(look, const StintLaunch(place: Place.chats)),
          );
          await tester.pumpWidget(app!);
          await settle(tester);
          final scope = tester.widget<StudioScope>(
            find.byType(StudioScope).first,
          );
          final chat = scope.notifier!.chats.firstWhere(
            (talk) => talk.members.length == 2,
          );
          await scope.host.currentState!.openTalk(chat.id);
          await settle(tester);

          final words = tester
              .state<EditableTextState>(find.byType(EditableText).last)
              .widget
              .controller;
          for (final written in const ['', 'One', 'One\nTwo\nThree']) {
            words.text = written;
            await settle(tester);
            // Where the caret stands after the last word.
            final field = tester
                .state<EditableTextState>(find.byType(EditableText).last)
                .renderEditable;
            final line = field
                .localToGlobal(
                  field
                      .getLocalRectForCaret(
                        TextPosition(offset: written.length),
                      )
                      .center,
                )
                .dy;
            final end = field
                .localToGlobal(field.size.topRight(Offset.zero))
                .dx;
            final beside = [
              for (final node in heard(tester))
                if (node.getSemanticsData().hasAction(SemanticsAction.tap))
                  if (placeOf(node) case final place
                      when place.top < line &&
                          place.bottom > line &&
                          place.left >= end)
                    place.center.dy,
            ];
            expect(beside, hasLength(1), reason: '"$written"');
            expect(
              beside.single,
              moreOrLessEquals(line, epsilon: .6),
              reason: '"$written"',
            );
          }
          heardIt.dispose();
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
        },
      );
    }
  }
}
