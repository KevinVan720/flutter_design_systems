import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/ui_core_test.dart';

/// A button 120 by 48 with corners of [corner], and a line 4 outside it with
/// corners of [ring] while it has the focus, a veil with corners of [veil] under a
/// pointer.
class _Button extends StatelessWidget {
  const _Button(
    this.name, {
    required this.corner,
    this.ring = 0,
    this.veil = 0,
  });

  final String name;
  final double corner, ring, veil;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: () {},
    semanticLabel: name,
    builder: (context, states, _) => CustomPaint(
      painter: _Painter(this, states),
      child: const SizedBox(width: 120, height: 48),
    ),
  );
}

class _Painter extends CustomPainter {
  const _Painter(this.button, this.states);

  final _Button button;
  final Set<WidgetState> states;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    void draw(Rect rect, double corner, Paint paint) => canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(corner)),
      paint,
    );
    draw(box, button.corner, Paint()..color = const Color(0xFF3366CC));
    if (states.contains(WidgetState.hovered)) {
      draw(box, button.veil, Paint()..color = const Color(0x22000000));
    }
    if (states.contains(WidgetState.focused)) {
      draw(
        box.inflate(4),
        button.ring,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_Painter oldDelegate) => true;
}

class _Frame extends CustomPainter {
  const _Frame(this.width);

  final double width;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width,
  );

  @override
  bool shouldRepaint(_Frame oldDelegate) => false;
}

/// A row of 48 at the top of a card with corners of 16, lit under a pointer over its
/// whole width, cut to the card's shape or not.
class _Row extends StatelessWidget {
  const _Row({required this.isCut});

  final bool isCut;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: Color(0xFFEEEEEE),
      borderRadius: BorderRadius.all(Radius.circular(16)),
    ),
    child: SizedBox(
      width: 200,
      height: 120,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(isCut ? 16 : 0),
        child: Align(
          alignment: Alignment.topCenter,
          child: RawButton(
            onPressed: () {},
            semanticLabel: 'Delivery',
            builder: (context, states, _) => ColoredBox(
              color: states.contains(WidgetState.hovered)
                  ? const Color(0x22000000)
                  : const Color(0x00000000),
              child: const SizedBox(width: 200, height: 48),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  Future<List<String>> read(WidgetTester tester, List<Widget> buttons) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 24,
            children: buttons,
          ),
        ),
      ),
    );
    final report = await tester.runDesignCheck(
      const DesignEdgeShapeCheck(label: 'Mine'),
    );
    expect(report.label, 'Mine');
    return report.problems;
  }

  testWidgets('what a pointer brings in a card keeps to its corners', (
    tester,
  ) async {
    expect(await read(tester, const [_Row(isCut: true)]), isEmpty);
    expect(await read(tester, const [_Row(isCut: false)]), [
      for (final hand in ['pointer', 'finger'])
        'what a $hand brings on a button "Delivery" is drawn 6.6 px out of the '
            'corner of the panel round it',
    ]);
  });

  testWidgets('a line that has its control\'s own shape', (tester) async {
    expect(
      await read(tester, const [
        _Button('Round', corner: 8, ring: 12, veil: 8),
        _Button('Square', corner: 0),
        _Button('Pill', corner: 24, ring: 28, veil: 24),
        // 2 + 4 * (1 - .5 * .5 * .5): less than the two together.
        _Button('Nearly square', corner: 2, ring: 5.5, veil: 2),
      ]),
      isEmpty,
    );
  });

  testWidgets('a line with other corners is named, and what is right', (
    tester,
  ) async {
    expect(
      await read(tester, const [
        _Button('Search', corner: 8, veil: 8),
        _Button('Data', corner: 0, ring: 4),
        _Button('Under', corner: 8, ring: 12, veil: 3),
      ]),
      [
        'the focus\'s line on a button "Search" has corners of 0 at the top left, '
            '4 outside a shape of 8: 12 is right',
        'the focus\'s line on a button "Data" has corners of 4 at the top left, '
            '4 outside a shape of 0: 0 is right',
        'what a pointer brings on a button "Under" has corners of 3 at the top '
            'left, on a shape of 8: 8 is right',
        'what a finger brings on a button "Under" has corners of 3 at the top '
            'left, on a shape of 8: 8 is right',
      ],
    );
  });

  testWidgets('a fill that a clip rounds has the corners of the clip', (
    tester,
  ) async {
    Widget clipped(String name, double ring) => ClipRRect(
      clipBehavior: Clip.none,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: const ColoredBox(color: Color(0xFF3366CC)),
            ),
          ),
          _Button(name, corner: 12, ring: ring, veil: 12),
        ],
      ),
    );
    expect(await read(tester, [clipped('Mine', 16)]), isEmpty);
    expect(await read(tester, [clipped('Mine', 8)]), hasLength(1));
  });

  testWidgets('a corner of a fill that stays under an opaque line', (
    tester,
  ) async {
    Widget framed(double width) => CustomPaint(
      foregroundPainter: _Frame(width),
      child: const _Button('Mine', corner: 12, ring: 16, veil: 12),
    );
    // The corners differ by 4, and so by 1.7 at the most.
    expect(await read(tester, [framed(4)]), isEmpty);
    expect(await read(tester, [framed(2)]), [
      'a line on a button "Mine" has corners of 8 at the top left, on a shape of '
          '12: 12 is right',
    ]);
  });

  testWidgets('a page without a control', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    final report = await tester.runDesignCheck(const DesignEdgeShapeCheck());
    expect(report.problems, isEmpty);
    expect(report.advisories, isNotEmpty);
  });
}
