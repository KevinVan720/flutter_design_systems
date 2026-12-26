// What stands on a key, a panel or a row keeps its state as the part is pressed and springs back.
import 'package:flutter_test/flutter_test.dart';
import 'package:appliance_ui/appliance_ui.dart';

void main() {
  var begun = 0;
  setUp(() => begun = 0);
  Widget counted() => _Begins(onBegin: () => begun++);

  for (final (name, make) in <(String, Widget Function(Widget))>[
    ('a key', (child) => ApplianceButton(onPressed: () {}, child: child)),
    ('a panel', (child) => AppliancePanel(onTap: () {}, child: child)),
    (
      'a row',
      (child) => ApplianceListTile(
        title: const Text('A'),
        trailing: child,
        onTap: () {},
      ),
    ),
    (
      'a key on a panel',
      (child) => AppliancePanel(
        child: ApplianceButton(onPressed: () {}, child: child),
      ),
    ),
  ]) {
    testWidgets('$name pressed keeps what stands on it', (tester) async {
      await tester.pumpWidget(
        ApplianceApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 400, child: make(counted())),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final press = await tester.startGesture(
        tester.getCenter(find.byType(_Begins)),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await press.up();
      await tester.pumpAndSettle();
      expect(begun, 1);
    });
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
