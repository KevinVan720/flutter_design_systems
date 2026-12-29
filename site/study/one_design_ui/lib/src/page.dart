part of '../stint_one_design.dart';

/// One of Stint's pages. A phone's places say their name, or their answer,
/// large in the empty part over the page, and it goes as the page scrolls;
/// every other page has its small name in the line of its buttons.
class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    this.answer,
    this.under,
    this.facts,
    this.mark,
    this.back,
    this.acts = const [],
    this.views,
    this.scroll = true,
    this.glow,
    this.footer,
    required this.body,
  });

  final String title;

  /// What stands large in the empty part; the [title] when null.
  final Widget? answer;

  /// What stands under it.
  final Widget? under;

  /// What is said under the name in the line of the buttons.
  final String? facts;
  final Widget? mark;
  final VoidCallback? back;
  final List<Widget> acts;

  /// The page's views.
  final Widget? views;
  final bool scroll;
  final OneGlow? glow;
  final Widget? footer;
  final Widget body;

  /// The room at the page's sides.
  static double sideOf(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= oneWideWidth ? 20 : 10;

  /// Whether the page at [context] has the empty part over it.
  static bool isTall(BuildContext context) =>
      context.workspace.phone &&
      (context.look.feel.headroom ?? OneFeel.standard.headroom!) > 0;

  // How much further in than its bar the page begins and ends.
  static double _start(BuildContext context, double width) =>
      math.max(sideOf(context), (width - OneScreen.cards) / 2) -
      math.max(12, (width - OneScreen.maxWidthOf(context)) / 2);

  // How much further in than its bar's keys the page ends: a button with a face
  // stands there, where a sign has its own room. Beside another act the bar
  // keeps 6 of it.
  static double _edge(BuildContext context, double width, int acts) {
    return math.max(0, _start(context, width) - (acts > 1 ? 6 : 0));
  }

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, box) => _build(context, box.maxWidth));

  Widget _build(BuildContext context, double width) {
    final host = context.workspace;
    final place = host.phone && back == null && mark == null;
    // What a place begins stands beside the bar, under the thumb.
    final shown = [
      for (final act in this.acts)
        if (!(place && (act is Builder || act is _Tool && act.begins))) act,
    ];
    final edge = _edge(context, width, shown.length);
    final acts = [
      for (final (i, act) in shown.indexed)
        i == shown.length - 1 && act is! _Tool
            ? Padding(
                padding: EdgeInsetsDirectional.only(end: edge),
                child: act,
              )
            : act,
    ];
    final tall = place && isTall(context);
    final leading = back == null
        ? null
        : _Tool(OneIcons.back, label: context.words.back, onPressed: back);
    // The bar has 16 before a name. On the page a name begins with the words, and
    // a picture with the cards.
    final name = host.phone || back != null
        ? _name(context)
        : context.kit.toEdge(
            context,
            _start(context, width) + (mark == null ? 18 : 0) - 16,
            _name(context),
          );
    final sliver = OneSliverAppBar(
      title: name,
      largeTitle: tall ? answer ?? Text(title) : null,
      subtitle: under,
      leading: leading,
      automaticallyImplyLeading: false,
      actions: acts,
      isLarge: tall,
    );
    final views = switch (this.views) {
      final views? => Padding(
        padding: EdgeInsets.only(top: 2, bottom: host.phone ? 10 : 16),
        child: views,
      ),
      null => null,
    };
    if (scroll && mark == null) {
      return StandsAtItsEnd(
        child: OneScreen(
          key: context.scrollKey,
          glow: glow,
          appBar: sliver,
          foot: footer,
          slivers: [
            if (views != null) SliverToBoxAdapter(child: views),
            SliverToBoxAdapter(child: InsidePage(child: body)),
          ],
        ),
      );
    }
    final fixed = LayoutBuilder(
      builder: (context, box) {
        final margins = EdgeInsets.symmetric(
          horizontal: math.max(
            sideOf(context),
            ((box.maxWidth - OneScreen.cards) / 2).floorToDouble(),
          ),
        );
        final foot = MediaQuery.paddingOf(context).bottom;
        final under = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (views != null) Padding(padding: margins, child: views),
            Expanded(
              child: scroll
                  ? FadesUnder(
                      ground: context.colors.page,
                      child: SingleChildScrollView(
                        padding: margins.copyWith(top: 6, bottom: 32 + foot),
                        child: body,
                      ),
                    )
                  : Padding(padding: margins, child: body),
            ),
            if (footer case final footer?)
              Padding(
                padding: margins.copyWith(top: 8, bottom: 16 + foot),
                child: footer,
              ),
          ],
        );
        if (tall) {
          final media = MediaQuery.of(context);
          final type = context.look.textTheme.headline;
          // The line of the buttons, which stays over what scrolls.
          final bar =
              12 +
              media.padding.top +
              math.max(
                48,
                media.textScaler.scale(type.fontSize!) * type.height!,
              );
          return NestedScrollView(
            key: context.scrollKey,
            headerSliverBuilder: (context, _) => [
              SliverOverlapAbsorber(
                handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                  context,
                ),
                sliver: sliver,
              ),
            ],
            body: InsidePage(
              child: Padding(
                padding: EdgeInsets.only(top: bar),
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: under,
                ),
              ),
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OneAppBar(
              title: name,
              leading: leading,
              automaticallyImplyLeading: false,
              actions: acts,
            ),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: under,
              ),
            ),
          ],
        );
      },
    );
    // A phone's page with something of its own at its foot has no fade there.
    return tall || glow != null
        ? OneScreen.custom(glow: glow, child: fixed)
        : RawAboveKeyboard(child: fixed);
  }

  Widget _name(BuildContext context) {
    final type = context.look.textTheme;
    final name = StintTitle(title);
    if (mark == null && facts == null) return name;
    return Row(
      spacing: 12,
      children: [
        // The line of the buttons is as high as they are.
        if (mark case final mark?) MediaQuery.withNoTextScaling(child: mark),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DefaultTextStyle.merge(
                // Beside a picture it is one of two lines.
                style: mark == null
                    ? null
                    : TextStyle(
                        fontSize: type.title.fontSize,
                        height: type.title.height,
                      ),
                child: name,
              ),
              if (facts case final facts? when !largeText(context))
                Text(
                  facts,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.secondary,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A part of a page under its name.
class _Section extends StatelessWidget {
  const _Section({required this.title, this.end, required this.child});

  final String title;
  final Widget? end;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      OneSectionHeader(
        title: Text(title),
        trailing: end,
        // A page keeps its own room over it.
        style: const OneStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.fromLTRB(18, 2, 18, 8)),
        ),
      ),
      child,
    ],
  );
}

/// The two halves of a page in a wide window: what one looks at, which stays,
/// and what one touches, which scrolls. Each has the page's height.
class _LookAndTouch extends StatelessWidget {
  const _LookAndTouch({required this.look, required this.touch});

  final Widget look, touch;

  @override
  Widget build(BuildContext context) {
    final foot = MediaQuery.paddingOf(context).bottom;
    Widget half(Symbol name, Widget child) => ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: KeptList(
        name,
        child: StandsAtItsEnd(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(top: 4, bottom: 28 + foot),
            child: InsidePage(child: child),
          ),
        ),
      ),
    );
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          // What is touched is heard first, and gone through with Tab.
          Expanded(
            flex: 2,
            child: Semantics(
              sortKey: const semantics.OrdinalSortKey(2),
              container: true,
              explicitChildNodes: true,
              child: FocusTraversalOrder(
                order: const NumericFocusOrder(2),
                child: FocusTraversalGroup(child: half(#look, look)),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Semantics(
              sortKey: const semantics.OrdinalSortKey(1),
              container: true,
              explicitChildNodes: true,
              child: FocusTraversalOrder(
                order: const NumericFocusOrder(1),
                child: FocusTraversalGroup(child: half(#touch, touch)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A talk over its field. It runs over the page's margins, so that the talk
/// scrolls at the window's edge.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({
    required this.talk,
    required this.field,
    this.beside = false,
  });

  final Widget talk, field;

  /// Whether something stands at its end, where it then stops short.
  final bool beside;

  @override
  Widget build(BuildContext context) {
    final side = _Page.sideOf(context), phone = context.isPhone;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PositionedDirectional(
          start: -side,
          end: beside ? 0 : -side,
          top: 0,
          bottom: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: FadesUnder(ground: context.colors.page, child: talk),
              ),
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  side,
                  8,
                  beside ? 0 : side,
                  (phone ? 12 : 20) + MediaQuery.paddingOf(context).bottom,
                ),
                child: field,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
