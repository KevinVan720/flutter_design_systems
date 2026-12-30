// The list of a combobox and of a multi-select hangs from the well, as far from it as
// a select's, under it and over it, and the line under the well makes way for it.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/panel.dart';
import 'package:frosted_ui/src/frosted/parts/well.dart';

const _words = ['Draft', 'Review', 'Final'];

final Map<String, Widget Function()> _fields = {
  'combobox': () => FrostedCombobox<String>(
    labelText: 'State',
    helperText: 'As the team sees it',
    options: _words,
    value: 'Draft',
    onSelected: (_) {},
  ),
  'multi-select': () => FrostedMultiSelect<String>(
    labelText: 'States',
    helperText: 'As the team sees them',
    options: _words,
    values: const [],
    onChanged: (_) {},
  ),
};

void main() {
  for (final MapEntry(key: name, value: field) in _fields.entries) {
    for (final over in [false, true]) {
      testWidgets("a $name's list hangs 4 clear ${over ? 'over' : 'under'} "
          'its well', (tester) async {
        await tester.pumpWidget(
          FrostedApp(
            home: Align(
              alignment: over ? Alignment.bottomCenter : Alignment.topCenter,
              child: SizedBox(width: 320, child: field()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final well = tester.getRect(find.byType(FrostedWell));
        // How much of the help shows.
        double help() => [
          for (final e
              in find
                  .ancestor(
                    of: find.textContaining('As the team sees'),
                    matching: find.byType(AnimatedOpacity),
                  )
                  .evaluate())
            (e.widget as AnimatedOpacity).opacity,
        ].fold(1, (a, b) => a * b);
        expect(help(), 1);

        await tester.tapAt(well.center);
        await tester.pumpAndSettle();
        final list = tester.getRect(find.byType(FrostedPanel));
        expect(over ? well.top - list.bottom : list.top - well.bottom, 4);
        expect(help(), 0);
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }
  }
}
