// What stands in a dialog keeps its state as the dialog finishes opening.
import 'dart:async' show unawaited;

import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  var begun = 0;
  setUp(() => begun = 0);
  Widget counted() => _Begins(onBegin: () => begun++);

  testWidgets('a dialog keeps what it holds as it opens', (tester) async {
    late BuildContext page;
    await tester.pumpWidget(
      CyberdeckApp(
        home: Builder(
          builder: (context) {
            page = context;
            return const SizedBox();
          },
        ),
      ),
    );
    unawaited(
      showCyberdeckDialog<void>(context: page, builder: (_) => counted()),
    );
    await tester.pumpAndSettle();
    expect(find.byType(_Begins), findsOneWidget);
    expect(begun, 1);
  });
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
