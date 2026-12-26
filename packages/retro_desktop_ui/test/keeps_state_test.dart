// What stands in a row keeps its state as the row is pressed and chosen.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() {
  var begun = 0;
  setUp(() => begun = 0);
  Widget counted() => _Begins(onBegin: () => begun++);

  for (final (theme, data) in [
    ('Platinum', RetroDesktopThemeData.classic()),
    (
      'Chisel',
      RetroDesktopThemeData(
        colors: RetroDesktopThemeData.classic().colors,
        appearance: RetroDesktopAppearance.chisel,
      ),
    ),
  ]) {
    for (final (name, make) in <(String, Widget Function(Widget, bool))>[
      (
        'a row',
        (child, on) => RetroDesktopListTile(
          title: const Text('A'),
          trailing: child,
          onPressed: () {},
          selected: on,
        ),
      ),
      (
        'a choice',
        (child, on) =>
            RetroDesktopChoiceBox(onPressed: () {}, selected: on, child: child),
      ),
    ]) {
      testWidgets('$name pressed and chosen keeps what stands in it, $theme', (
        tester,
      ) async {
        Widget app(bool on) => RetroDesktopApp(
          theme: data,
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 400, child: make(counted(), on)),
          ),
        );
        await tester.pumpWidget(app(false));
        await tester.pumpAndSettle();
        final press = await tester.startGesture(
          tester.getCenter(find.byType(_Begins)),
        );
        await tester.pump(const Duration(milliseconds: 200));
        await press.up();
        await tester.pumpAndSettle();
        await tester.pumpWidget(app(true));
        await tester.pumpAndSettle();
        expect(begun, 1);
      });
    }
  }
}

// Says each time its state begins: once, unless something above it was built anew.
class _Begins extends StatefulWidget {
  const _Begins({required this.onBegin});

  final VoidCallback onBegin;

  @override
  State<_Begins> createState() => _BeginsState();
}

class _BeginsState extends State<_Begins> {
  @override
  void initState() {
    super.initState();
    widget.onBegin();
  }

  @override
  Widget build(BuildContext context) => const SizedBox(width: 80, height: 20);
}
