import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

/// A part with a button in it, which it wraps in a colour while it has the
/// focus.
class _Swelling extends StatefulWidget {
  const _Swelling({required this.keeps});

  /// Whether what is in it stays the same widget.
  final bool keeps;

  @override
  State<_Swelling> createState() => _SwellingState();
}

class _SwellingState extends State<_Swelling> {
  final _node = FocusNode();
  final _inside = GlobalKey();

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _node,
    onFocusChange: (_) => setState(() {}),
    child: Semantics(
      label: 'Card',
      button: true,
      child: SizedBox(
        width: 200,
        height: 80,
        child: _node.hasPrimaryFocus
            ? ColoredBox(color: Colors.amber, child: _person)
            : _person,
      ),
    ),
  );

  Widget get _person => KeyedSubtree(
    key: widget.keeps ? _inside : null,
    child: Center(
      child: TextButton(onPressed: () {}, child: const Text('Person')),
    ),
  );
}

void main() {
  const check = DesignTabRoundCheck(label: 'Mine');

  Future<DesignReport> read(WidgetTester tester, List<Widget> children) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 600);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: Column(children: children)),
      ),
    );
    return tester.runDesignCheck(check);
  }

  Widget button(String name) => TextButton(onPressed: () {}, child: Text(name));

  testWidgets('a page Tab goes round is right', (tester) async {
    final report = await read(tester, [
      button('One'),
      const _Swelling(keeps: true),
      button('Two'),
    ]);
    expect(report.label, 'Mine');
    expect(report, hasNoDesignProblems);
  });

  testWidgets('a card that builds its content anew catches Tab', (
    tester,
  ) async {
    final report = await read(tester, [
      button('One'),
      const _Swelling(keeps: false),
      button('Two'),
    ]);
    expect(report.problems, [
      'Tab comes back to a button "Card" and not to a button "One", where it '
          'began: it is caught in one control',
    ]);
  });

  testWidgets('a control out of view is named', (tester) async {
    final report = await read(tester, [
      button('One'),
      SizedBox(
        width: 200,
        height: 60,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topLeft,
            maxHeight: 200,
            child: Column(children: [button('In sight'), button('Far down')]),
          ),
        ),
      ),
    ]);
    expect(
      report.problems.single,
      startsWith('Tab to a button "Far down" leaves it out of view ('),
    );
  });

  testWidgets('a page with nothing to go to says so', (tester) async {
    final report = await read(tester, const [Text('Words')]);
    expect(report.problems, ['Tab reaches no control on the page']);
  });
}
