// A button at the end of a page's title, in a bar or in a head alone, has the title's middle, by the capitals.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:neumorphism_ui/src/neumorphism/helpers/cap_label.dart'
    show neumorphicCapHeight;

import 'support.dart';

void main() {
  setUpAll(loadNeumorphicFonts);

  final button = NeumorphicButton(onPressed: () {}, child: const Text('Save'));
  final heads = <String, Widget>{
    'a bar': NeumorphicAppBar(title: const Text('Notes'), actions: [button]),
    'a head': NeumorphicPageHead(title: const Text('Notes'), trailing: button),
  };
  for (final MapEntry(key: name, value: head) in heads.entries) {
    for (final scale in [1.0, 2.0]) {
      for (final width in [390.0, 1200.0]) {
        testWidgets('$name $width wide, text $scale: one middle', (
          tester,
        ) async {
          tester.view
            ..devicePixelRatio = 1
            ..physicalSize = Size(width, 800);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.pumpWidget(
            NeumorphicApp(
              home: Align(alignment: Alignment.topCenter, child: head),
            ),
          );
          await tester.pumpAndSettle();
          double middle(String word) {
            final words = tester.renderObject<RenderParagraph>(
              find.descendant(
                of: find.text(word),
                matching: find.byType(RichText),
              ),
            );
            final size = words.textScaler.scale(words.text.style!.fontSize!);
            return words.localToGlobal(Offset.zero).dy +
                words.getDryBaseline(
                  words.constraints,
                  TextBaseline.alphabetic,
                )! -
                size * neumorphicCapHeight / 2;
          }

          expect(middle('Save'), closeTo(middle('Notes'), .5));
        });
      }
    }
  }
}
