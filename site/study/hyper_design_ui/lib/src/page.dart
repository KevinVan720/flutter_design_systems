part of '../stint_hyper_design.dart';

/// One of Stint's pages: its name in the line of its buttons, and what it holds
/// going out softly under them.
class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    this.titleStyle,
    this.facts,
    this.mark,
    this.back,
    this.acts = const [],
    this.views,
    this.scroll = true,
    this.footer,
    required this.body,
  });

  final String title;
  final TextStyle? titleStyle;

  /// What is said under the name.
  final String? facts;
  final Widget? mark;
  final VoidCallback? back;
  final List<Widget> acts;

  /// The page's views.
  final Widget? views;
  final bool scroll;
  final Widget? footer;
  final Widget body;

  /// The room at the page's sides.
  static double sideOf(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= hyperWideWidth ? 24 : 12;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, box) => _build(context, box.maxWidth));

  Widget _build(BuildContext context, double width) {
    final phone = context.workspace.phone;
    final place = phone && back == null && mark == null;
    // What a place begins stands beside the bar, under the thumb.
    final shown = [
      for (final act in this.acts)
        if (!(place && (act is Builder || act is _Tool && act.begins))) act,
    ];
    // The bar ends a little further out than the page, for signs that have room
    // of their own: a button with a face ends where the page does.
    final acts = [
      for (final (i, act) in shown.indexed)
        i == shown.length - 1 && act is! _Tool && !phone
            ? Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: act,
              )
            : act,
    ];
    final leading = back == null
        ? null
        : _Tool(HyperIcons.back, label: context.words.back, onPressed: back);
    // A page that one goes back from has its name in the middle, as the phone's
    // own have it.
    final middle = phone && back != null && mark == null;
    // The name begins where the words on the cards do, a picture where the cards
    // do.
    final style = back != null
        ? null
        : HyperStyle(
            padding: WidgetStatePropertyAll(
              EdgeInsetsDirectional.fromSTEB(
                sideOf(context) + (mark == null ? 16 : 0) - 8,
                phone ? 6 : 14,
                phone ? 12 : 18,
                phone ? 6 : 14,
              ),
            ),
          );
    final views = switch (this.views) {
      final views? => Padding(
        padding: const EdgeInsets.only(top: 2, bottom: 12),
        child: views,
      ),
      null => null,
    };
    // Details and Comments, one that scrolls and one that doesn't, keep the
    // control over them.
    if (scroll && mark == null && !middle) {
      final page = CustomScrollView(
        slivers: [
          HyperSliverAppBar(
            title: _name(context, middle: middle),
            leading: leading,
            automaticallyImplyLeading: false,
            actions: acts,
            centerTitle: middle,
            isLarge: false,
            style: style,
          ),
          HyperSliverPage(
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [?views, body],
              ),
            ),
          ),
        ],
      );
      return footer == null
          ? page
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: page),
                Padding(
                  padding: _margins(
                    context,
                    width,
                  ).copyWith(top: 8, bottom: _foot(context)),
                  child: footer,
                ),
              ],
            );
    }
    final margins = _margins(context, width);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HyperAppBar(
          title: _name(context, middle: middle),
          leading: leading,
          automaticallyImplyLeading: false,
          actions: acts,
          centerTitle: middle,
          style: style,
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (views != null) Padding(padding: margins, child: views),
                Expanded(
                  child: scroll
                      ? _FadesUnder(
                          child: SingleChildScrollView(
                            padding: margins.copyWith(
                              top: 4,
                              bottom: 16 + MediaQuery.paddingOf(context).bottom,
                            ),
                            child: body,
                          ),
                        )
                      : Padding(padding: margins, child: body),
                ),
                if (footer case final footer?)
                  Padding(
                    padding: margins.copyWith(top: 8, bottom: _foot(context)),
                    child: footer,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static double _foot(BuildContext context) =>
      16 + MediaQuery.paddingOf(context).bottom;

  /// The page's margins: what it holds is at most [hyperPageWidth] wide.
  static EdgeInsets _margins(BuildContext context, double width) =>
      EdgeInsets.symmetric(
        horizontal: math.max(sideOf(context), (width - hyperPageWidth) / 2),
      );

  Widget _name(BuildContext context, {required bool middle}) {
    final type = context.look.textTheme;
    // A place's name is large and light, as HyperOS has it.
    final style =
        titleStyle ??
        (middle
            ? type.title
            : mark != null || back != null
            ? type.headline
            : type.largeTitle.copyWith(fontSize: 26, height: 34 / 26));
    final name = StintTitle(
      title,
      style: style,
      alignment: middle ? Alignment.center : AlignmentDirectional.centerStart,
    );
    final Widget line;
    if (mark == null && facts == null) {
      line = name;
    } else {
      line = Row(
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
                  style: TextStyle(
                    fontSize: type.title.fontSize,
                    height: 22 / type.title.fontSize!,
                  ),
                  child: StintTitle(title),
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
    return line;
  }
}

/// What scrolls away goes out softly under what stands over it.
class _FadesUnder extends StatelessWidget {
  const _FadesUnder({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final page = context.colors.page;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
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
                  colors: [page, page.withValues(alpha: 0)],
                ),
              ),
            ),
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
      HyperSectionHeader(title: Text(title), trailing: end),
      child,
    ],
  );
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
              Expanded(child: _FadesUnder(child: talk)),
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
