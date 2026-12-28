// An app can have two toasters over all its pages, one for its middle and one
// for its foot. The inner fills the outer, and what keeps one's toasts clear
// keeps the other's.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _window = Size(900, 700);
const double _side = 200;

typedef _Toasters = ({
  GlobalKey<RawToasterState> outer,
  GlobalKey<RawToasterState> inner,
});

Future<_Toasters> _pump(
  WidgetTester tester, {
  _Toasters? again,
  RawNavigationMode mode = RawNavigationMode.sidebar,
  EdgeInsets inset = EdgeInsets.zero,
}) async {
  tester.view.physicalSize = _window;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final toasters =
      again ??
      (
        outer: GlobalKey<RawToasterState>(),
        inner: GlobalKey<RawToasterState>(),
      );
  RawToaster toaster(GlobalKey<RawToasterState> key, Widget child) =>
      RawToaster(
        key: key,
        alignment: Alignment.center,
        toastBuilder: (context, details) => SizedBox(
          width: 100,
          height: 40,
          child: Text(details.toast.message),
        ),
        child: child,
      );
  await tester.pumpWidget(
    harness(
      RawAdaptiveShell(
        mode: mode,
        destinations: const [
          RawNavigationDestination(label: 'Books', icon: SizedBox()),
          RawNavigationDestination(label: 'Add', icon: SizedBox()),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        destinationBuilder: (context, d, details) => Text(d.label),
        navigationBuilder: (context, details) => SizedBox(
          width: _side,
          child: Column(children: details.destinations),
        ),
        body: const Text('Page'),
      ),
      wrap: (context, navigator) => toaster(
        toasters.outer,
        Padding(padding: inset, child: toaster(toasters.inner, navigator!)),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return toasters;
}

Future<double> _middleOf(
  WidgetTester tester,
  GlobalKey<RawToasterState> toaster,
) async {
  final toast = toaster.currentState!.show(const RawToast(message: 'Saved'));
  await tester.pumpAndSettle();
  final at = tester.getCenter(
    find
        .ancestor(of: find.text('Saved'), matching: find.byType(SizedBox))
        .first,
  );
  toast.dismiss();
  await tester.pumpAndSettle();
  return at.dx;
}

void main() {
  testWidgets('both stand in the middle of the page beside a side bar', (
    tester,
  ) async {
    final toasters = await _pump(tester);
    final page = _side + (_window.width - _side) / 2;
    expect(await _middleOf(tester, toasters.inner), page);
    expect(await _middleOf(tester, toasters.outer), page);
  });

  testWidgets(
    'both stand in the middle of the window once a bar takes its place',
    (tester) async {
      final toasters = await _pump(tester);
      await _pump(tester, again: toasters, mode: RawNavigationMode.bar);
      expect(await _middleOf(tester, toasters.inner), _window.width / 2);
      expect(await _middleOf(tester, toasters.outer), _window.width / 2);
    },
  );

  testWidgets('one round a part of the page keeps its parts to itself', (
    tester,
  ) async {
    final toasters = await _pump(
      tester,
      inset: const EdgeInsets.only(right: 100),
    );
    expect(
      await _middleOf(tester, toasters.inner),
      _side + (_window.width - 100 - _side) / 2,
    );
    expect(await _middleOf(tester, toasters.outer), _window.width / 2);
  });
}
