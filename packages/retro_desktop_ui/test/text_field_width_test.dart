// How wide a text field stands: its measure, or what a style or the theme says.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart' show RawTextFormField;

void main() {
  Future<double> width(
    WidgetTester tester, {
    RetroDesktopStyle? own,
    RetroDesktopStyle? theme,
  }) async {
    var data = RetroDesktopThemeData.classic();
    if (theme != null) data = data.copyWith(textFieldTheme: theme);
    await tester.pumpWidget(
      RetroDesktopApp(
        theme: data,
        home: Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(
            width: 700,
            child: RetroDesktopTextField(labelText: 'Ask', style: own),
          ),
        ),
      ),
    );
    return tester.getSize(find.byType(RawTextFormField)).width;
  }

  const whole = RetroDesktopStyle(
    maximumSize: WidgetStatePropertyAll(Size.infinite),
  );
  const wide = RetroDesktopStyle(
    maximumSize: WidgetStatePropertyAll(Size(600, double.infinity)),
  );

  testWidgets('a field keeps to its measure', (tester) async {
    expect(await width(tester), RetroDesktopTextField.measure);
  });

  testWidgets('a style or the theme says how wide a field stands', (
    tester,
  ) async {
    expect(await width(tester, own: whole), 700);
    expect(await width(tester, theme: wide), 600);
    expect(await width(tester, own: whole, theme: wide), 700);
  });
}
