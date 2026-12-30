import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// A shell's page and its bar are painted apart, and a bar that has gone isn't
// painted at all.
class _Counts extends CustomPainter {
  _Counts(this.changes) : super(repaint: changes);

  final ValueNotifier<int> changes;
  int painted = 0;

  @override
  void paint(Canvas canvas, Size size) => painted++;

  @override
  bool shouldRepaint(_Counts old) => false;
}

void main() {
  for (final under in [false, true]) {
    testWidgets(
      'its page and its bar are painted apart${under ? ', a page '
                'under the bar too' : ''}',
      (t) async {
        final page = _Counts(ValueNotifier(0)), bar = _Counts(ValueNotifier(0));
        addTearDown(page.changes.dispose);
        addTearDown(bar.changes.dispose);
        late StateSetter set;
        var shown = true;
        await t.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(size: Size(400, 800)),
              child: StatefulBuilder(
                builder: (context, setState) {
                  set = setState;
                  return RawAdaptiveShell(
                    mode: RawNavigationMode.bar,
                    extendBody: under,
                    showNavigation: shown,
                    destinations: [
                      for (final label in ['Today', 'Tasks'])
                        RawNavigationDestination(
                          label: label,
                          icon: const SizedBox.square(dimension: 20),
                        ),
                    ],
                    selectedIndex: 0,
                    onDestinationSelected: (_) {},
                    destinationBuilder: (context, destination, details) =>
                        const SizedBox.square(dimension: 40),
                    navigationBuilder: (context, details) => CustomPaint(
                      painter: bar,
                      child: Row(children: details.destinations),
                    ),
                    body: CustomPaint(
                      painter: page,
                      child: const SizedBox.expand(),
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        (int, int) painted() => (page.painted, bar.painted);
        final (p, b) = painted();
        expect(p, greaterThan(0));
        expect(b, greaterThan(0));

        page.changes.value++;
        await t.pump();
        expect(painted(), (p + 1, b));
        bar.changes.value++;
        await t.pump();
        expect(painted(), (p + 1, b + 1));

        set(() => shown = false);
        await t.pumpAndSettle();
        final gone = bar.painted;
        bar.changes.value++;
        await t.pump();
        expect(bar.painted, gone);

        set(() => shown = true);
        await t.pump();
        await t.pump(const Duration(milliseconds: 50));
        expect(bar.painted, greaterThan(gone));
        await t.pumpAndSettle();
      },
    );
  }
}
