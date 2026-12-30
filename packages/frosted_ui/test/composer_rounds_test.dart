// A composer keeps its height as one begins to write in it, and its rounds have one size.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart';

void main() {
  final standard = FrostedThemeData();
  for (final (icons, theme) in [
    ('', standard),
    (
      ', icon buttons of 44 elsewhere',
      standard.copyWith(
        components: standard.components.copyWith(
          iconButton: FrostedStyle.from(minimumSize: const Size.square(44)),
        ),
      ),
    ),
  ]) {
    for (final variant in FrostedComposerVariant.values) {
      testWidgets('${variant.name}$icons', (tester) async {
        final words = TextEditingController();
        addTearDown(words.dispose);
        await tester.pumpWidget(
          FrostedApp(
            theme: theme,
            home: Center(
              child: FrostedComposer(
                variant: variant,
                controller: words,
                onSend: (_) {},
                onVoice: () {},
                onAttach: () {},
              ),
            ),
          ),
        );
        double faceOf(IconData icon) => tester
            .getSize(
              find
                  .ancestor(
                    of: find.byIcon(icon),
                    matching: find.byType(FrostedGlass),
                  )
                  .first,
            )
            .height;
        final empty = tester.getSize(find.byType(FrostedComposer));
        expect(faceOf(FrostedGlyphs.microphone), 40);
        final attach = find
            .bySemanticsLabel(
              FrostedLocalizations.of(
                tester.element(find.byType(FrostedComposer)),
              ).attach,
            )
            .first;
        expect(
          tester
              .getSize(
                find
                    .descendant(of: attach, matching: find.byType(FrostedGlass))
                    .first,
              )
              .height,
          40,
        );
        words.text = 'See you at eight';
        await tester.pumpAndSettle();
        expect(faceOf(FrostedGlyphs.arrowUp), 40);
        expect(tester.getSize(find.byType(FrostedComposer)), empty);
      }, variant: TargetPlatformVariant.all());
    }
  }
}
