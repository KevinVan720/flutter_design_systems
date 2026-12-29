part of '../stint_appliance.dart';

/// What the device prints: a slip that has come out of its slot, torn off at the
/// foot.
class _Slip extends StatelessWidget {
  const _Slip({required this.child});

  final Widget child;

  static Color of(ApplianceThemeData t) =>
      t.colors.brightness == Brightness.light
      ? const Color(0xFFFFFEFA)
      : Color.lerp(t.colors.surface, t.colors.text, .1)!;

  /// What stays free at the sides of the paper.
  static const margin = _inset;

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme, c = t.colors;
    final paper = PhysicalShape(
      clipper: const _TornOff(),
      color: of(t),
      elevation: 2,
      shadowColor: c.shade,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(margin, 20, margin, 28),
            child: child,
          ),
          // The shade of the slot it hangs from.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 14,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF000000).withValues(alpha: .32),
                      const Color(0x00000000),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 16,
          child: ApplianceSurface(
            decoration: ApplianceSurfaceDecoration.well(
              c,
              fill: c.slot,
              radius: 8,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(_inset, 7, _inset, 0),
          child: ClipRect(
            clipper: const _BelowSlot(),
            child: MediaQuery.disableAnimationsOf(context)
                ? paper
                // It comes out of the slot as the page opens. On a page that comes
                // back scrolled it hangs there as it did.
                : TweenAnimationBuilder<double>(
                    tween: Tween(begin: context.leftAt > 0 ? 1 : 0, end: 1),
                    duration: const Duration(milliseconds: 620),
                    curve: Curves.easeOutCubic,
                    builder: (context, out, child) => FractionalTranslation(
                      translation: Offset(0, out - 1),
                      transformHitTests: false,
                      child: child,
                    ),
                    child: paper,
                  ),
          ),
        ),
      ],
    );
  }
}

/// All under the slot's edge, the paper's shadow at its sides too.
class _BelowSlot extends CustomClipper<Rect> {
  const _BelowSlot();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-12, 0, size.width + 12, size.height + 12);

  @override
  bool shouldReclip(_BelowSlot old) => false;
}

/// A sheet with a foot torn along its teeth.
class _TornOff extends CustomClipper<Path> {
  const _TornOff();

  @override
  Path getClip(Size size) {
    final teeth = math.max(1, (size.width / 9).round());
    final step = size.width / teeth;
    final path = Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - 5);
    for (var i = teeth; i > 0; i--) {
      path
        ..lineTo((i - .5) * step, size.height)
        ..lineTo((i - 1) * step, size.height - 5);
    }
    return path..close();
  }

  @override
  bool shouldReclip(_TornOff old) => false;
}

/// The line a printer draws between two parts of a slip; two of them under what
/// is added up.
class _Dashes extends StatelessWidget {
  const _Dashes({this.twice = false});

  final bool twice;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: twice ? 5 : 1.5,
    width: double.infinity,
    child: CustomPaint(
      painter: _DashPainter(
        context.applianceTheme.colors.textMuted.withValues(alpha: .7),
        twice: twice,
      ),
    ),
  );
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color, {required this.twice});

  final Color color;
  final bool twice;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (final y in [0.0, if (twice) size.height - 1.2]) {
      for (var x = 0.0; x < size.width; x += 7) {
        canvas.drawRect(
          Rect.fromLTWH(x, y, math.min(4, size.width - x), 1.2),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) =>
      old.color != color || old.twice != twice;
}

/// The head of a slip: what it is, and what is said of it.
class _SlipHead extends StatelessWidget {
  const _SlipHead(this.title, {this.facts});

  final String title;
  final String? facts;

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        spacing: 2,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: t.textTheme.heading.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          if (facts case final facts?)
            Text(
              facts,
              textAlign: TextAlign.center,
              style: t.textTheme.secondary,
            ),
        ],
      ),
    );
  }
}

/// A line of a slip that ends in a figure.
class _SlipLine extends StatelessWidget {
  const _SlipLine(this.words, this.figure, {this.strong = false});

  final Widget words;
  final String figure;
  final bool strong;

  static TextStyle figures(ApplianceThemeData t, {bool strong = false}) => t
      .textTheme
      .figure
      .copyWith(fontWeight: strong ? FontWeight.w600 : FontWeight.w400);

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: ApplianceSpacing.regular,
      children: [
        Expanded(child: words),
        Text(figure, style: figures(context.applianceTheme, strong: strong)),
      ],
    ),
  );
}
