part of '../stint_retro_desktop.dart';

/// What the desk gives the window of a page: whether it stands in front, and its
/// close box.
class _Frame extends InheritedWidget {
  const _Frame({required this.active, this.onClose, required super.child});

  final bool active;
  final VoidCallback? onClose;

  static _Frame? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Frame>();

  @override
  bool updateShouldNotify(_Frame old) =>
      active != old.active || (onClose == null) != (old.onClose == null);
}

/// One of Stint's pages in its window: the title in the stripes, a line of facts,
/// the tools, and what it holds on the machine's grey. In the hand the window is
/// the screen, and its title shares the line with its keys.
class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    this.facts = const [],
    this.back,
    this.acts = const [],
    this.views,
    this.scroll = true,
    this.track = false,
    this.talk = false,
    this.footer,
    required this.body,
  });

  final String title;

  /// What the page is about, on the strip under its title.
  final List<String> facts;
  final VoidCallback? back;
  final List<Widget> acts;

  /// The page's views, which stay while it scrolls.
  final Widget? views;
  final bool scroll;

  /// Whether a page that does not scroll has the scroll bar all the same.
  final bool track;

  /// Whether it holds a talk, which scrolls by itself: the window's bar is the
  /// talk's then ([_TalkFrame]).
  final bool talk;
  final Widget? footer;
  final Widget body;

  static EdgeInsets marginsOf(BuildContext context) =>
      EdgeInsets.all(context.isPhone ? 12 : 16);

  /// The machine's scroll bar, which stands at the window's end.
  static const bar = 16.0;

  /// How wide what a page holds is, for its columns. In a window it is told by
  /// the window's own width, less what the machine's own frame takes: a look
  /// with a slimmer or a heavier frame arranges a page no other way.
  static double roomOf(BuildContext context, BoxConstraints box) =>
      (_WindowWidth.of(context) ?? box.maxWidth) /
      MediaQuery.textScalerOf(context).scale(1);

  @override
  Widget build(BuildContext context) {
    final t = context.desk, inset = marginsOf(context);
    final frame = _Frame.of(context);
    final windowed = context.host.beside;
    // The window itself keeps the room at its sides, for the strip under its
    // title too; the scroll bar stands at its very end.
    final edge = context.inHand
        ? inset
        : t.density.apply(inset, Directionality.of(context));
    final bar = (scroll || track || talk) && windowed ? _Page.bar : 0.0;
    // From the window's end to that of what it holds.
    final end = bar == 0 ? 0.0 : bar + edge.right;
    final around = context.inHand
        ? inset
        : EdgeInsetsDirectional.only(
            top: inset.top,
            end: talk ? 0 : end,
            bottom: inset.bottom,
          );
    final Widget inside = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: scroll
              ? _Scrolls(key: context.scrollKey, padding: around, child: body)
              : bar > 0 && !talk
              ? LayoutBuilder(
                  builder: (context, box) => _Scrolls(
                    key: context.scrollKey,
                    padding: around,
                    child: SizedBox(
                      height: math.max(0, box.maxHeight - around.vertical),
                      child: body,
                    ),
                  ),
                )
              : Padding(
                  padding: around,
                  child: _BarRoom(end, child: body),
                ),
        ),
        if (footer case final footer?)
          Padding(
            padding: context.inHand
                ? inset.copyWith(top: 10)
                : EdgeInsetsDirectional.fromSTEB(0, 10, end, inset.bottom),
            child: SafeArea(
              top: false,
              left: false,
              right: false,
              child: footer,
            ),
          ),
      ],
    );
    return RawRoutePresentationScope(
      presentation: back == null
          ? RawRoutePresentation.root
          : RawRoutePresentation.pushed,
      child: context.inHand
          ? _OverKeyboard(
              color: t.colors.platinum,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HandTitle(title, back: back, acts: acts),
                  if (views case final views?)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                      child: views,
                    ),
                  Expanded(child: inside),
                ],
              ),
            )
          : LayoutBuilder(
              builder: (context, box) => _WindowWidth(
                // 14: the machine's own frame, both its sides.
                box.maxWidth - 14 - inset.horizontal - bar,
                child: RetroDesktopWindowScope(
                  active: frame?.active ?? true,
                  compact: false,
                  child: RetroDesktopWindow(
                    title: Text(title, maxLines: 1),
                    onClose: frame?.onClose,
                    info: facts.isEmpty ? null : Text(facts.first),
                    infoEnd: facts.length < 2
                        ? null
                        : Padding(
                            padding: EdgeInsetsDirectional.only(end: end),
                            child: Text(facts.skip(1).join(context.words.dot)),
                          ),
                    toolbar: back == null && acts.isEmpty && views == null
                        ? null
                        : _Tools(
                            back: back,
                            views: views,
                            acts: acts,
                            start: edge.left,
                            end: bar + edge.right,
                          ),
                    fills: true,
                    padding: EdgeInsetsDirectional.only(
                      start: inset.left,
                      end: bar == 0 ? inset.right : 0,
                    ).resolve(Directionality.of(context)),
                    child: inside,
                  ),
                ),
              ),
            ),
    );
  }
}

/// How wide a page's window is inside the machine's own frame ([_Page.roomOf]).
class _WindowWidth extends InheritedWidget {
  const _WindowWidth(this.width, {required super.child});

  final double width;

  static double? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_WindowWidth>()?.width;

  @override
  bool updateShouldNotify(_WindowWidth old) => width != old.width;
}

/// The room a talk leaves at its window's end, for the scroll bar and the margin.
class _BarRoom extends InheritedWidget {
  const _BarRoom(this.end, {required super.child});

  final double end;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BarRoom>()?.end ?? 0;

  @override
  bool updateShouldNotify(_BarRoom old) => end != old.end;
}

/// What a page can do, for the line of its controls.
class _Acts extends InheritedWidget {
  const _Acts(this.acts, {required super.child});

  final List<Widget> acts;

  static List<Widget> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Acts>()?.acts ?? const [];

  /// Those that stand at the end of the tasks' controls. Beside an open task
  /// there is room for the list's own controls only.
  static List<Widget> besideControls(BuildContext context) {
    final acts = of(context);
    return acts.isEmpty || context.crew.c.draft != null ? const [] : acts;
  }

  @override
  bool updateShouldNotify(_Acts old) => acts != old.acts;
}

/// A phone's page, as high as the keyboard leaves it. It is a window as wide as
/// the screen: words on it take a window's ink, not the desk's.
class _OverKeyboard extends StatelessWidget {
  const _OverKeyboard({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ink = context.desk.colors.text;
    return ColoredBox(
      color: color,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: ink),
        child: IconTheme.merge(
          data: IconThemeData(color: ink),
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: MediaQuery.removeViewInsets(
              context: context,
              removeBottom: true,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// What scrolls in a window: with the machine's own scroll bar beside it, or
/// under a finger without one.
class _Scrolls extends StatefulWidget {
  const _Scrolls({super.key, required this.padding, required this.child});

  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  State<_Scrolls> createState() => _ScrollsState();
}

class _ScrollsState extends State<_Scrolls> {
  final controller = PageScroll();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    controller.standIn(context);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Tab walks what scrolls by itself, however far it has scrolled.
    final view = FocusTraversalGroup(
      policy: StintPaneTraversalPolicy(
        requestFocusCallback: FocusTraversalGroup.maybeOf(context)
            ?.requestFocusCallback,
      ),
      child: SingleChildScrollView(
        controller: controller,
        padding: widget.padding,
        child: InsidePage(child: widget.child),
      ),
    );
    return context.host.beside
        ? _Barred(controller: controller, child: view)
        : view;
  }
}

/// What scrolls in a window on the desk, over the channel of its scroll bar, which
/// stays where there is nothing to scroll.
class _Barred extends StatelessWidget {
  const _Barred({required this.controller, required this.child});

  final ScrollController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      PositionedDirectional(
        top: 0,
        end: 0,
        bottom: 0,
        width: _Page.bar,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.desk.colors.platinumLight,
            border: BorderDirectional(
              start: BorderSide(color: context.desk.colors.bevelDark),
            ),
          ),
        ),
      ),
      RetroDesktopScrollArea(controller: controller, child: child),
    ],
  );
}

/// A window's tools on one line, or the views on a line of their own where they
/// need it.
class _Tools extends StatelessWidget {
  const _Tools({
    this.back,
    this.views,
    required this.acts,
    required this.start,
    required this.end,
  });

  final VoidCallback? back;
  final Widget? views;
  final List<Widget> acts;

  /// How far in they begin and end: where the page does.
  final double start, end;

  @override
  Widget build(BuildContext context) {
    final way = back == null
        ? null
        : _IconAct(
            icon: LucideIcons.arrowLeftDir,
            label: context.words.back,
            act: back,
          );
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(start, 10, end, 0),
      child: context.isPhone
          // The views of a small window are as wide as it.
          ? Row(
              spacing: 8,
              children: [
                ?way,
                Expanded(child: views ?? const SizedBox.shrink()),
                ...acts,
              ],
            )
          : SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: back == null && views == null
                    ? WrapAlignment.end
                    : WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (back != null || views != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        ?way,
                        if (views case final views?) Flexible(child: views),
                      ],
                    ),
                  if (acts.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: acts,
                    ),
                ],
              ),
            ),
    );
  }
}

/// A phone's title bar: the way back, the title, the stripes, and the keys.
class _HandTitle extends StatelessWidget {
  const _HandTitle(this.title, {this.back, required this.acts});

  final String title;
  final VoidCallback? back;
  final List<Widget> acts;

  @override
  Widget build(BuildContext context) {
    final t = context.desk, c = t.colors, band = t.titleBar.highlighted;
    final ground = band ? t.titleBar.color ?? c.highlight : c.platinum;
    final bar = Container(
      decoration: BoxDecoration(
        color: ground,
        border: Border(bottom: BorderSide(color: c.outline)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Row(
              spacing: 8,
              children: [
                if (back != null)
                  _IconAct(
                    icon: LucideIcons.arrowLeftDir,
                    label: context.words.back,
                    act: back,
                  ),
                Expanded(
                  // The title as long as it is, and the stripes for the rest.
                  child: LayoutBuilder(
                    builder: (context, box) => Row(
                      spacing: 10,
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: box.maxWidth - 10,
                          ),
                          child: Semantics(
                            header: true,
                            child: StintTitle(
                              title,
                              style: t.textTheme.big.copyWith(
                                color: band
                                    ? t.titleBar.textColor ?? c.onHighlight
                                    : c.text,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: band
                              ? const SizedBox.shrink()
                              : SizedBox(
                                  height: 14,
                                  child: CustomPaint(painter: _Stripes(c)),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
                ...acts,
              ],
            ),
          ),
        ),
      ),
    );
    return StintUnderSigns(ground: ground, child: bar);
  }
}

/// The stripes of a title bar.
class _Stripes extends CustomPainter {
  const _Stripes(this.colors);

  final RetroDesktopColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 12) return;
    for (var y = 0.0; y + 2 <= size.height; y += 3) {
      canvas
        ..drawRect(
          Rect.fromLTWH(0, y, size.width, 1),
          Paint()..color = colors.bevelDark,
        )
        ..drawRect(
          Rect.fromLTWH(0, y + 1, size.width, 1),
          Paint()..color = colors.bevelLight,
        );
    }
  }

  @override
  bool shouldRepaint(_Stripes old) => old.colors != colors;
}

/// A [page], with what belongs to it in a window of its own beside it. It stays
/// the same page as its [side] comes and goes.
class _Pair extends StatelessWidget {
  const _Pair({required this.page, required this.title, required this.side});

  final Widget page;
  final String title;
  final Widget? side;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: _Desk.edge,
    children: [
      Expanded(
        // Tab walks a window whole before the one beside it.
        child: FocusTraversalGroup(
          policy: StintPaneTraversalPolicy(
            requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                ?.requestFocusCallback,
          ),
          child: page,
        ),
      ),
      if (side case final side?)
        SizedBox(
          width: 332,
          child: FocusTraversalGroup(
            policy: StintPaneTraversalPolicy(
              requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                  ?.requestFocusCallback,
            ),
            child: Align(
              alignment: Alignment.topCenter,
              // One window is in use at a time, and that is the page's own.
              child: RetroDesktopWindowScope(
                active: false,
                compact: false,
                child: RetroDesktopWindow(
                  title: Text(title, maxLines: 1),
                  fills: true,
                  padding: EdgeInsets.zero,
                  child: PagePart(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
                      child: _InWindow(child: side),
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
