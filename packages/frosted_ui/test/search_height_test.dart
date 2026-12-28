import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart' show RawTapTargetScope;

void main() {
  testWidgets('a search field and the link that looks like one have the height '
      'that the theme says, or their style', (tester) async {
    Future<List<double>> heights({double? theme, double? style}) async {
      final own = style == null
          ? null
          : FrostedStyle(minimumSize: WidgetStatePropertyAll(Size(0, style)));
      await tester.pumpWidget(
        FrostedApp(
          debugShowCheckedModeBanner: false,
          brightness: Brightness.light,
          theme: theme == null
              ? null
              : FrostedThemeData().copyWith(
                  controlHeights: FrostedControlHeights(
                    medium: theme,
                    large: theme,
                  ),
                ),
          // Where an app lets a finger's target be smaller than the look's own.
          home: RawTapTargetScope(
            targets: FrostedThemeData.defaultTapTargets.copyWith(
              touch: const Size.square(40),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FrostedSearchField(hintText: 'Field', style: own),
                  FrostedSearchLink(
                    hintText: 'Link',
                    style: own,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      // A theme changes little by little.
      await tester.pumpAndSettle();
      return [
        tester.getSize(find.byType(FrostedSearchField)).height,
        tester.getSize(find.byType(FrostedSearchLink)).height,
      ];
    }

    expect(await heights(), [44, 44]);
    expect(await heights(theme: 40), [40, 40]);
    expect(await heights(theme: 40, style: 48), [48, 48]);
  });
}
