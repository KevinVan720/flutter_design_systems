part of '../stint_sketch.dart';

/// The notebook's paper, as the look's theme rules it.
class _Paper extends StatelessWidget {
  const _Paper({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme, c = t.colors;
    return DecoratedBox(
      decoration: t.paper.resolve(
        paper: c.paper,
        line: c.hairline,
        margin: c.danger.withValues(alpha: 0),
      ),
      child: child,
    );
  }
}

/// A wire of the binding, a little off its course as a hand draws it.
void _wire(
  Canvas canvas,
  Path wire,
  Offset a,
  Offset b, {
  required Color ink,
  required Color hole,
}) {
  final line = Paint()
    ..color = ink
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 1.5;
  for (final at in [a, b]) {
    canvas
      ..drawCircle(at, 3.4, Paint()..color = hole)
      ..drawCircle(at, 3.4, line..strokeWidth = 1.1);
  }
  canvas.drawPath(wire, line..strokeWidth = 1.7);
}

/// The rings that hold the page to the contents beside it.
class _Binding extends StatelessWidget {
  const _Binding();

  static const width = 30.0;

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme, c = t.colors;
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        child: CustomPaint(
          painter: _BindingPainter(
            ink: c.pencil,
            hole: c.sunk,
            fold: c.hairline,
            wander: t.effects.line,
          ),
        ),
      ),
    );
  }
}

class _BindingPainter extends CustomPainter {
  const _BindingPainter({
    required this.ink,
    required this.hole,
    required this.fold,
    required this.wander,
  });

  final Color ink, hole, fold;
  final double wander;

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 40.0;
    final middle = size.width / 2, off = SketchRandom(0x71b5);
    canvas.drawLine(
      Offset(middle, 0),
      Offset(middle, size.height),
      Paint()
        ..color = fold
        ..strokeWidth = 1,
    );
    for (var y = 24.0; y < size.height - 8; y += gap) {
      final a = Offset(5, y + (off.next() - .5) * 1.6 * wander);
      final b = Offset(size.width - 5, y + (off.next() - .5) * 1.6 * wander);
      final up = 7 + off.next() * 1.6 * wander;
      _wire(
        canvas,
        Path()
          ..moveTo(a.dx, a.dy)
          ..cubicTo(a.dx + 1, a.dy - up, b.dx - 1, b.dy - up, b.dx, b.dy),
        a,
        b,
        ink: ink,
        hole: hole,
      );
    }
  }

  @override
  bool shouldRepaint(_BindingPainter old) =>
      ink != old.ink ||
      hole != old.hole ||
      fold != old.fold ||
      wander != old.wander;
}

/// The rings at the head of a phone's pad.
class _PadRings extends StatelessWidget {
  const _PadRings();

  static const height = 24.0;

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme, c = t.colors;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _PadPainter(
            ink: c.pencil,
            hole: c.sunk,
            wander: t.effects.line,
          ),
        ),
      ),
    );
  }
}

class _PadPainter extends CustomPainter {
  const _PadPainter({
    required this.ink,
    required this.hole,
    required this.wander,
  });

  final Color ink, hole;
  final double wander;

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 30.0;
    final rings = ((size.width - 24) / gap).floor(), off = SketchRandom(0x9ad);
    final first = (size.width - (rings - 1) * gap) / 2;
    for (var i = 0; i < rings; i++) {
      final x = first + i * gap + (off.next() - .5) * 1.4 * wander;
      final foot = Offset(x, size.height - 6);
      _wire(
        canvas,
        Path()
          ..moveTo(foot.dx, foot.dy)
          ..cubicTo(foot.dx - 5, foot.dy - 6, foot.dx - 4, 2, foot.dx, -2),
        foot,
        foot,
        ink: ink,
        hole: hole,
      );
    }
  }

  @override
  bool shouldRepaint(_PadPainter old) =>
      ink != old.ink || hole != old.hole || wander != old.wander;
}

/// A page of the notebook: its name and what can be done on one line, its views
/// under them, and what is written on it.
class _Page extends StatelessWidget {
  const _Page({
    this.mark,
    required this.title,
    this.facts = const [],
    this.back,
    this.acts = const [],
    this.views,
    this.scroll = true,
    this.bleeds = false,
    this.footer,
    required this.body,
  });

  /// Whose page it is, before its name.
  final Widget? mark;
  final String title;
  final List<String> facts;
  final VoidCallback? back;
  final List<Widget> acts;

  /// The page's views, which stay while it scrolls.
  final Widget? views;
  final bool scroll;

  /// Whether what does not scroll with the page keeps its own margins, as a talk
  /// does: it scrolls over the page's whole width.
  final bool bleeds;
  final Widget? footer;
  final Widget body;

  /// Where a wide page's head begins, and how high it is.
  static const headTop = 18.0, headHeight = 48.0;

  static EdgeInsets marginsOf(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return EdgeInsets.all(
      context.isPhone
          ? SketchSpacing.regular
          : width < 1200
          ? SketchSpacing.large
          : SketchSpacing.huge,
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final t = context.sketchTheme.textTheme;
      final phone = context.isPhone, inset = marginsOf(context);
      // A page takes what a window of 1440 leaves it beside the contents, and
      // stands in the middle of a wider one. With a margin it begins at the same
      // place, its head as wide as the talk under it: a project's name stays as
      // its margin goes with the talk.
      final most = 1440 - _Contents.widthOf(context) - _Binding.width;
      final margined = _Margined.beside(context);
      final whole = box.maxWidth + (margined ? _Margined.width : 0);
      final start = math.max(0.0, ((whole - most) / 2).floorToDouble());
      final end = margined
          ? math.max(
              0.0,
              box.maxWidth - start - context.kit.talkWidth - inset.horizontal,
            )
          : start;
      final sides =
          inset +
          EdgeInsetsDirectional.only(
            start: start,
            end: end,
          ).resolve(Directionality.of(context));
      // The same for each view of a page: what stands over them keeps its place.
      final bodyTop = phone ? 14.0 : 20.0;
      // Enlarged, what can be done stands under the name.
      final under =
          acts.isNotEmpty &&
          !phone &&
          largeText(context) &&
          box.maxWidth / MediaQuery.textScalerOf(context).scale(1) < 560;
      final name = Semantics(
        header: true,
        child: StintTitle(
          title,
          style: phone
              ? t.headline
              : mark == null
              ? t.display
              : t.headline,
        ),
      );
      // A sign has no face: at the line's end it stands on the edge itself.
      Widget deeds = Row(
        mainAxisSize: MainAxisSize.min,
        spacing: phone ? 0 : SketchSpacing.small,
        children: acts,
      );
      if (acts.isNotEmpty &&
          acts.last is! SketchButton &&
          acts.last is! _When) {
        deeds = _ToEdge(child: deeds);
      }
      final page = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (phone && box.maxHeight > 480) const _PadRings(),
          StintRoom(
            padding: sides.copyWith(
              top: phone ? 0 : headTop,
              bottom: phone ? 4 : 8,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: phone ? 44 : headHeight),
              child: Row(
                children: [
                  if (back case final back?)
                    // Its sign begins where the page does.
                    Transform.translate(
                      offset: Offset(
                        Directionality.of(context) == TextDirection.rtl
                            ? _ToEdge.by
                            : -_ToEdge.by,
                        0,
                      ),
                      child: _IconAct(
                        icon: LucideIcons.arrowLeftDir,
                        label: context.words.back,
                        act: back,
                      ),
                    ),
                  if (mark case final mark? when !phone) ...[
                    mark,
                    const SizedBox(width: SketchSpacing.medium),
                  ],
                  Expanded(
                    child: facts.isEmpty || phone
                        ? name
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [name, Facts(facts)],
                          ),
                  ),
                  if (!under && acts.isNotEmpty) ...[
                    const SizedBox(width: SketchSpacing.small),
                    deeds,
                  ],
                ],
              ),
            ),
          ),
          if (under)
            Padding(
              padding: sides.copyWith(top: 0, bottom: SketchSpacing.small),
              child: context.kit.run(acts),
            ),
          if (views case final views?)
            Padding(padding: sides.copyWith(top: 0, bottom: 0), child: views)
          else
            Padding(
              padding: sides.copyWith(top: 0, bottom: 0),
              child: const SketchDivider(seed: 0x11e),
            ),
          Expanded(
            // Tab walks what scrolls by itself, however far it has scrolled.
            child: FocusTraversalGroup(
              policy: StintPaneTraversalPolicy(
                requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                    ?.requestFocusCallback,
              ),
              child: scroll
                  ? StandsAtItsEnd(
                      child: SingleChildScrollView(
                        key: context.scrollKey,
                        child: InsidePage(
                          child: StintRoom(
                            padding: sides.copyWith(top: bodyTop),
                            child: body,
                          ),
                        ),
                      ),
                    )
                  : bleeds
                  ? _Sides(sides, child: body)
                  : Padding(
                      padding: sides.copyWith(top: bodyTop, bottom: 0),
                      child: _Sides(EdgeInsets.zero, child: body),
                    ),
            ),
          ),
          if (footer case final footer?)
            SafeArea(
              top: false,
              left: false,
              right: false,
              child: Padding(
                padding: sides.copyWith(
                  top: SketchSpacing.small,
                  bottom: SketchSpacing.medium,
                ),
                child: footer,
              ),
            ),
        ],
      );
      return RawRoutePresentationScope(
        presentation: back == null
            ? RawRoutePresentation.root
            : RawRoutePresentation.pushed,
        child: _Paper(
          child: Padding(
            padding: EdgeInsets.only(
              top: MediaQuery.paddingOf(context).top,
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: MediaQuery.removeViewInsets(
              context: context,
              removeBottom: true,
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: page,
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// What a page leaves free beside its body, for a talk that scrolls over all of it.
class _Sides extends InheritedWidget {
  const _Sides(this.sides, {required super.child});

  final EdgeInsets sides;

  static EdgeInsets of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Sides>()?.sides ??
      _Page.marginsOf(context);

  @override
  bool updateShouldNotify(_Sides old) => sides != old.sides;
}

/// Cuts what scrolls at its head and foot only: a line drawn by hand runs a
/// little past the page's edges.
class _PastEdges extends CustomClipper<Rect> {
  const _PastEdges();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(-8, 0, size.width + 8, size.height);

  @override
  bool shouldReclip(_PastEdges old) => false;
}

/// A [page], and what it is about in its margin, past a line drawn down the
/// paper: it stays the same page as its [side] comes and goes.
class _Margined extends StatelessWidget {
  const _Margined({required this.page, required this.side});

  final Widget page;
  final Widget? side;

  static const width = 336.0;

  /// Whether something stands in the margin of the page.
  static bool beside(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_HasMargin>()?.has ?? false;

  @override
  Widget build(BuildContext context) {
    // Tab walks the page whole before its margin, however far either has
    // scrolled.
    Widget pane(Widget child) => FocusTraversalGroup(
      policy: StintPaneTraversalPolicy(
        requestFocusCallback: FocusTraversalGroup.maybeOf(context)
            ?.requestFocusCallback,
      ),
      child: child,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _HasMargin(side != null, child: pane(page))),
        if (side case final side?)
          RawToasterKeepClear(
            edge: RawKeepClearEdge.end,
            child: SizedBox(
              width: width,
              child: StintPane.side(
                child: pane(
                  _Paper(
                    child: CustomPaint(
                      painter: _MarginPainter(
                        SketchColors.mix(
                          context.inks.danger,
                          .5,
                          context.inks.paper,
                        ),
                        rtl: Directionality.of(context) == TextDirection.rtl,
                      ),
                      child: PagePart(
                        child: SingleChildScrollView(
                          primary: false,
                          child: StintRoom(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              24,
                              28,
                              24,
                              32,
                            ),
                            child: _Ground(_GroundKind.margin, child: side),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The red line down a page that divides it from its margin.
class _MarginPainter extends CustomPainter {
  const _MarginPainter(this.ink, {required this.rtl});

  final Color ink;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = ink
      ..strokeWidth = 1;
    for (final at in const [1.0, 4.0]) {
      final x = rtl ? size.width - at : at;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
  }

  @override
  bool shouldRepaint(_MarginPainter old) => ink != old.ink || rtl != old.rtl;
}

/// Whether the page has something in its margin.
class _HasMargin extends InheritedWidget {
  const _HasMargin(this.has, {required super.child});

  final bool has;

  @override
  bool updateShouldNotify(_HasMargin old) => has != old.has;
}
