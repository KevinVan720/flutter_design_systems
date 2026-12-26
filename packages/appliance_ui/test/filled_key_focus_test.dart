// A filled key after a press, hovered or focused: its words carry no line
// under them (it read as a link); its lamp leaks from under it instead, deep
// on a light housing and pale on a dark one, out when it has no focus.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;

TextDecoration? _decoration(WidgetTester tester) {
  final rich = tester.widget<RichText>(
    find.descendant(
      of: find.byType(ApplianceButton),
      matching: find.byType(RichText),
    ),
  );
  return rich.text.style?.decoration;
}

void main() {
  testWidgets('a focused filled key draws no line under its words', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      ApplianceApp(
        brightness: Brightness.light,
        home: Center(
          child: ApplianceButton.filled(
            focusNode: focus,
            onPressed: () {},
            child: const Text('Check out'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Check out'));
    await tester.pumpAndSettle();
    expect(_decoration(tester), anyOf(isNull, TextDecoration.none));
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    focus.requestFocus();
    await tester.pumpAndSettle();
    expect(focus.hasFocus, isTrue);
    expect(_decoration(tester), anyOf(isNull, TextDecoration.none));
  });

  for (final mode in Brightness.values) {
    testWidgets("a focused filled key's lamp stands out from the housing, "
        'out without (${mode.name})', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        ApplianceApp(
          brightness: mode,
          home: Center(
            child: ApplianceButton.filled(
              focusNode: focus,
              onPressed: () {},
              child: const Text('Check out'),
            ),
          ),
        ),
      );
      Color lamp() => tester
          .widget<ApplianceSurface>(
            find
                .descendant(
                  of: find.byType(ApplianceButton),
                  matching: find.byType(ApplianceSurface),
                )
                .first,
          )
          .decoration
          .focus;
      await tester.pumpAndSettle();
      expect(lamp().a, 0);
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(lamp().a, greaterThan(0.5));
      final housing = ApplianceTheme.of(
        tester.element(find.byType(ApplianceButton)),
      ).colors.surface;
      expect(
        RawPalette.contrastRatio(lamp().withValues(alpha: 1), housing),
        greaterThan(3),
      );
    });
  }
}
