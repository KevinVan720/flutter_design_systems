// The glass: what it lets through, where it does, and how far an app turns it.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_ui/hyper_ui.dart';

import 'support.dart';

const _shade = Color(0xFF2B5C98);

/// Stripes of black and white, 8 wide.
class _Stripes extends CustomPainter {
  const _Stripes();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFFFFF),
    );
    for (var x = 0.0; x < size.width; x += 16) {
      canvas.drawRect(
        Rect.fromLTWH(x, 0, 8, size.height),
        Paint()..color = const Color(0xFF000000),
      );
    }
  }

  @override
  bool shouldRepaint(_Stripes old) => false;
}

Widget _over(Widget piece) => SizedBox(
  width: 320,
  height: 240,
  child: CustomPaint(
    painter: const _Stripes(),
    child: Center(child: piece),
  ),
);

const _pane = Key('pane');

Widget _glass({HyperMaterial material = HyperMaterial.glass}) => Builder(
  builder: (context) => HyperSurface(
    key: _pane,
    face: HyperFace(
      fill: HyperTheme.of(context).colors.menu,
      material: material,
      radius: 20,
    ),
    child: const SizedBox(width: 200, height: 120),
  ),
);

/// How far apart the lightest and the darkest place in the middle are.
Future<double> _range(WidgetTester tester) async {
  final picture = await seen(tester);
  final middle = tester.getCenter(find.byKey(_pane));
  final all = [
    for (var x = -40.0; x <= 40; x += 4)
      colorAt(tester, picture, middle + Offset(x, 0)).computeLuminance(),
  ];
  return all.reduce((a, b) => a > b ? a : b) -
      all.reduce((a, b) => a < b ? a : b);
}

void main() {
  testWidgets('glass blurs what lies behind it, the levers turn it', (
    tester,
  ) async {
    await show(tester, _over(_glass()));
    final standard = await _range(tester);
    expect(standard, lessThan(0.05), reason: 'the stripes have run together');

    await show(
      tester,
      _over(_glass()),
      feel: const HyperFeel(glass: HyperGlass(blur: 0)),
    );
    expect(await _range(tester), greaterThan(0.2), reason: 'clear');

    await show(
      tester,
      _over(_glass()),
      feel: const HyperFeel(glass: HyperGlass.off),
    );
    final solid = colorAt(
      tester,
      await seen(tester),
      tester.getCenter(find.byKey(_pane)),
    );
    expect(near(solid, const Color(0xFFFFFFFF)), isTrue, reason: '$solid');
    await clear(tester);
  });

  testWidgets('who asks for more contrast sees through nothing', (
    tester,
  ) async {
    await show(tester, _over(_glass()), strong: true);
    expect(await _range(tester), 0);
    await clear(tester);
  });

  testWidgets('on a ground of its own a page is of glass', (tester) async {
    late HyperThemeData inside;
    Widget page(HyperBackdrop? backdrop) => SizedBox(
      width: 320,
      height: 300,
      child: HyperScene(
        backdrop: backdrop,
        child: Center(
          child: HyperCard(
            key: _pane,
            child: SizedBox(
              width: 200,
              height: 120,
              child: Builder(
                builder: (context) {
                  inside = HyperTheme.of(context);
                  return const Text('Clear until four');
                },
              ),
            ),
          ),
        ),
      ),
    );
    Color words() => tester
        .renderObject<RenderParagraph>(
          find.descendant(
            of: find.text('Clear until four'),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style!
        .color!;

    const sky = HyperBackdrop(
      shade: _shade,
      picture: CustomPaint(painter: _Stripes()),
    );
    await show(tester, page(sky));
    expect(inside.colors.isScene, isTrue);
    expect(words(), const Color(0xFFFFFFFF));
    // The ground's own colour and what is behind come through.
    final card = colorAt(
      tester,
      await seen(tester),
      tester.getRect(find.byKey(_pane)).bottomCenter - const Offset(0, 20),
    );
    expect(card.b, greaterThan(card.r), reason: 'tinted: $card');
    expect(await _range(tester), lessThan(0.6));

    // Without one, a plain page.
    await show(tester, page(null));
    expect(inside.colors, HyperColors.light);
    expect(words(), HyperColors.light.ink);
    await clear(tester);
  });

  testWidgets('a ground under the places tints the bar too', (tester) async {
    Widget app(HyperBackdrop? backdrop) => SizedBox(
      width: 370,
      height: 780,
      child: HyperScaffold(
        backdrop: backdrop,
        destinations: const [
          HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Today'),
          HyperDestination(icon: HyperIcon(HyperIcons.time), label: 'Time'),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: const SizedBox.expand(),
      ),
    );
    Color name() => DefaultTextStyle.of(
      tester.element(find.text('Time')),
    ).style.color!;
    await show(tester, app(const HyperBackdrop(shade: _shade)));
    expect(name().computeLuminance(), greaterThan(0.5));
    await show(tester, app(null));
    expect(name().computeLuminance(), lessThan(0.4));
    await clear(tester);
  });

  testWidgets('rows that open a choice, act, and say something', (
    tester,
  ) async {
    var acted = 0;
    await show(
      tester,
      Column(
        spacing: 12,
        children: [
          HyperListGroup(
            children: [
              HyperListTile.hint(
                title: const Text('Finish setting up'),
                onTap: () => acted++,
              ),
              HyperListTile.choice(
                title: const Text('Sort by'),
                value: const Text('Due date'),
                onTap: () => acted++,
              ),
              HyperListTile.link(
                title: const Text('Add a place'),
                onTap: () => acted++,
              ),
            ],
          ),
        ],
      ),
    );
    TextStyle of(String words) =>
        DefaultTextStyle.of(tester.element(find.text(words))).style;
    expect(
      of('Finish setting up').fontSize,
      lessThan(of('Sort by').fontSize!),
    );
    expect(of('Add a place').color, HyperColors.light.accent);
    for (final words in ['Finish setting up', 'Sort by', 'Add a place']) {
      await tester.tap(find.text(words));
    }
    expect(acted, 3);
    await wait(tester);
    await clear(tester);
  });

  testWidgets('large text: the large title and the bar grow a little', (
    tester,
  ) async {
    Widget page() => SizedBox(
      width: 370,
      height: 780,
      child: HyperScaffold(
        destinations: const [
          HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Today'),
          HyperDestination(icon: HyperIcon(HyperIcons.time), label: 'Time'),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: const CustomScrollView(
          slivers: [
            HyperSliverAppBar(title: Text('Tasks'), largeTitle: Text('All')),
          ],
        ),
      ),
    );
    double high(String words) => tester.getSize(find.text(words)).height;
    await show(tester, page());
    final title = high('All'), name = high('Time');
    await show(tester, page(), scale: 2);
    expect(high('All') / title, closeTo(1.1, 0.03));
    expect(high('Time') / name, closeTo(1.3, 0.05));
    expect(tester.takeException(), isNull);
    await clear(tester);
  });
}
