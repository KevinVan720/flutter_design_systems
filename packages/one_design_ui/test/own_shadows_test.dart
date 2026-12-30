// The shadows a style gives a piece are drawn without a blur, which costs a phone's
// browser passes of its own in every frame.
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  for (final (name, smooth, fill) in const [
    ('round', 0.0, Color(0xFFFFFFFF)),
    ('eased', 0.6, Color(0xFFFFFFFF)),
    ('half clear', 0.0, Color(0x80FFFFFF)),
  ]) {
    testWidgets('a $name piece blurs none of its shadows', (tester) async {
      await tester.pumpWidget(
        OneApp(
          theme: OneThemeData.light(),
          home: Center(
            child: SizedBox(
              width: 120,
              height: 40,
              child: OneSurface(
                face: OneFace(
                  fill: fill,
                  radius: 12,
                  smooth: smooth,
                  shadows: const [
                    BoxShadow(
                      color: Color(0x40000000),
                      blurRadius: 12,
                      spreadRadius: 2,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(
        find.byType(OneSurface),
        paints..something((method, _) => method == #drawVertices),
      );
      expect(
        await tester.runDesignCheck(
          const DesignBlurCheck(label: 'One', mostOnWeb: 0),
        ),
        hasNoDesignProblems,
      );
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the head of a page keeps its points as the page scrolls', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      OneApp(
        home: OneScaffold(
          destinations: const [
            OneDestination(icon: OneIcon(OneIcons.home), label: 'Today'),
            OneDestination(icon: OneIcon(OneIcons.check), label: 'Tasks'),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: CustomScrollView(
            controller: scroll,
            slivers: const [
              OneSliverAppBar(title: Text('Today')),
              SliverToBoxAdapter(child: SizedBox(height: 3000)),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    scroll.jumpTo(400);
    await tester.pumpAndSettle();
    expect(
      await tester.runDesignCheck(
        const DesignBlurCheck(label: 'One', mostOnWeb: 0),
      ),
      hasNoDesignProblems,
    );
  });
}
