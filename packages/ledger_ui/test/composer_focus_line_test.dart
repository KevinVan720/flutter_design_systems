// While a composer's text has the focus its line is a field's rule: dark, and as
// heavy as the two rules a focused field has. It grows inward and nothing moves.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

Future<FocusNode> _show(
  WidgetTester tester, {
  required LedgerComposerKind kind,
  Brightness brightness = Brightness.light,
  LedgerStyle? style,
}) async {
  final focus = FocusNode();
  addTearDown(focus.dispose);
  await tester.pumpWidget(
    LedgerApp(
      currency: 'USD',
      brightness: brightness,
      home: Center(
        child: SizedBox(
          width: 360,
          child: LedgerComposer(
            kind: kind,
            focusNode: focus,
            hintText: 'Write a reply',
            onAttachPressed: () {},
            onVoicePressed: () {},
            onSubmitted: () {},
            style: style,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return focus;
}

BoxDecoration _paper(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find
                  .descendant(
                    of: find.byType(LedgerComposer),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            )
            .decoration
        as BoxDecoration;

BorderSide _line(WidgetTester tester) => (_paper(tester).border! as Border).top;

void main() {
  testWidgets(
    'the actions at both ends stand level',
    (tester) async {
      await _show(tester, kind: LedgerComposerKind.messages);
      final [attach, voice] = [
        for (final icon in find.byType(Icon).evaluate())
          tester.getCenter(find.byElementPredicate((e) => e == icon)),
      ];
      expect(attach.dy, closeTo(voice.dy, .6));
      expect(
        voice.dy,
        closeTo(tester.getCenter(find.byType(LedgerComposer)).dy, .6),
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  for (final kind in LedgerComposerKind.values) {
    for (final brightness in Brightness.values) {
      testWidgets('${kind.name}, ${brightness.name}: its line marks the focus '
          'and nothing moves', (tester) async {
        final focus = await _show(tester, kind: kind, brightness: brightness);
        final t = tester.element(find.byType(LedgerComposer)).ledgerTheme;
        List<Rect> places() => [
          tester.getRect(find.byType(LedgerComposer)),
          tester.getRect(find.byType(EditableText)),
          for (final icon in find.byType(Icon).evaluate())
            tester.getRect(find.byElementPredicate((e) => e == icon)),
        ];
        final rest = _line(tester), before = places();
        final corners = _paper(tester).borderRadius;
        expect(rest.color, t.border);
        expect(rest.width, 1);

        focus.requestFocus();
        await tester.pumpAndSettle();
        expect(_line(tester).color, t.headRule);
        expect(_line(tester).width, 2);
        expect(_line(tester).strokeAlign, BorderSide.strokeAlignInside);
        expect(_paper(tester).borderRadius, corners);
        expect(places(), before);

        focus.unfocus();
        await tester.pumpAndSettle();
        expect(_line(tester), rest);
      });
    }

    testWidgets('${kind.name}: the focus of an action beside the text is not '
        'its own', (tester) async {
      final focus = await _show(tester, kind: kind);
      final rest = _line(tester);
      focus
        ..requestFocus()
        ..nextFocus();
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isFalse);
      expect(_line(tester), rest);
    });

    testWidgets("${kind.name}: a style's own line wins", (tester) async {
      const own = BorderSide(color: Color(0xFF0000FF), width: 3);
      final focus = await _show(
        tester,
        kind: kind,
        style: const LedgerStyle(side: WidgetStatePropertyAll(own)),
      );
      expect(_line(tester).color, own.color);
      expect(_line(tester).width, own.width);
      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(_line(tester).color, own.color);
      expect(_line(tester).width, own.width);
    });
  }
}
