part of '../stint_we_design.dart';

/// The room at the sides of a phone's page, and in every cell.
const _side = 16.0;

/// The greatest width of a page beside a list: nearly what an ordinary desktop
/// leaves it, so that a wider window moves it and does not draw it out.
const _besideList = 1120.0;

/// How wide the pages under it may grow.
class _Column extends InheritedWidget {
  const _Column({required this.width, required super.child});

  final double width;

  /// The room at each side of a page [across] wide, [side] at least.
  static double beside(BuildContext context, double across, double side) {
    final column = context.dependOnInheritedWidgetOfExactType<_Column>();
    final width = column?.width ?? wePageWidth;
    return math.max(side, ((across - width) / 2).floorToDouble());
  }

  @override
  bool updateShouldNotify(_Column old) => width != old.width;
}

/// One of Stint's pages. On a phone its bar stands over it, and what decides
/// something at its foot; its cells run from edge to edge. A wider window has
/// its name over blocks, no wider than 1200 together.
class _Page extends StatelessWidget {
  const _Page({
    this.bar,
    this.head,
    this.under,
    this.scroll = true,
    this.bare = false,
    this.footer,
    required this.body,
  });

  /// What stands over the page on a phone, and what stays [under] it: the views
  /// of the page.
  final Widget? bar, under;

  /// What leads the page on a wider window.
  final Widget? head;
  final bool scroll;

  /// Whether the page has its own room at the sides.
  final bool bare;
  final Widget? footer;
  final Widget body;

  static double sideOf(BuildContext context) => context.isPhone ? _side : 24;

  @override
  Widget build(BuildContext context) {
    final phone = context.isPhone, side = sideOf(context);
    final colors = context.colors, safe = MediaQuery.paddingOf(context).bottom;
    return StintEdgeSigns(
      child: ColoredBox(
        color: colors.page,
        child: LayoutBuilder(
          builder: (context, box) {
            final margins = EdgeInsets.symmetric(
              horizontal: _Column.beside(context, box.maxWidth, side),
            );
            final head = phone ? null : this.head;
            final top = phone ? 12.0 : 16.0;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (phone) ?bar,
                if (phone)
                  if (under case final under?)
                    Padding(
                      padding: margins.copyWith(top: 4, bottom: bare ? 12 : 0),
                      child: under,
                    ),
                if (!scroll && head != null)
                  Padding(padding: margins.copyWith(top: 16), child: head),
                Expanded(
                  child: scroll
                      ? StandsAtItsEnd(
                          child: SingleChildScrollView(
                            key: context.scrollKey,
                            child: InsidePage(
                              child: StintRoom(
                                padding: margins.copyWith(
                                  top: top,
                                  bottom: 24 + (footer == null ? safe : 0),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  spacing: 16,
                                  children: [
                                    ?head,
                                    body,
                                    if (!phone)
                                      if (footer case final footer?)
                                        Align(
                                          alignment:
                                              AlignmentDirectional.centerEnd,
                                          child: footer,
                                        ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        )
                      : bare
                      ? body
                      : StintRoom(
                          padding: margins.copyWith(top: top),
                          child: body,
                        ),
                ),
                if (phone || !scroll)
                  if (footer case final footer?) _Foot(margins, child: footer),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// What stands at the foot of a page: on a phone a bar under a thin line. On a
/// wider window it shares the page's column and its ground.
class _Foot extends StatelessWidget {
  const _Foot(this.margins, {required this.child});

  final EdgeInsets margins;
  final Widget child;

  @override
  Widget build(BuildContext context) => RawToasterKeepClear(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.isPhone ? context.colors.bar : context.colors.page,
        border: context.isPhone
            ? Border(top: BorderSide(color: context.colors.line, width: .5))
            : null,
      ),
      child: Padding(
        padding: margins.copyWith(
          top: 12,
          bottom: 12 + MediaQuery.paddingOf(context).bottom,
        ),
        child: child,
      ),
    ),
  );
}

/// A page's name on a wider window, the way back before it and what can be done
/// at its end. On a phone the bar says all of it.
class _Head extends StatelessWidget {
  const _Head({
    required this.title,
    this.facts,
    this.back,
    this.acts = const [],
  });

  final String title;

  /// A quiet line under the name.
  final Widget? facts;
  final VoidCallback? back;
  final List<Widget> acts;

  @override
  Widget build(BuildContext context) {
    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: context.type.headline),
        ),
        ?facts,
      ],
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: double.infinity,
        // As high with a button in it as without one.
        minHeight: math.max(40, RawTapTargets.of(context).sizeOn().height),
      ),
      // What can be done goes under a name that needs the room.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 8,
        children: [
          if (back case final back?)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                StintEdgeSign(
                  sign: 10,
                  atStart: true,
                  child: context.kit.signButton(
                    context,
                    StudioSign.back,
                    context.words.back,
                    back,
                  ),
                ),
                Flexible(child: name),
              ],
            )
          else
            name,
          if (acts.isNotEmpty)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                ...acts.take(acts.length - 1),
                if (acts.last case final _Tool sign)
                  StintEdgeSign(sign: 18, child: sign)
                else
                  acts.last,
              ],
            ),
        ],
      ),
    );
  }
}

/// The bar over a phone's page: the name in the middle.
Widget _barOf(
  BuildContext context, {
  required String title,
  String? facts,
  VoidCallback? back,
  List<Widget> acts = const [],
}) {
  // The bar is as high with a second line as without; large words leave it to
  // the page.
  final two = facts != null && MediaQuery.textScalerOf(context).scale(35) <= 44;
  final name = Text(
    title,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: two ? const TextStyle(height: 1.2) : null,
  );
  return WeAppBar(
    automaticallyImplyLeading: false,
    leading: back == null
        ? null
        : context.kit.signButton(
            context,
            StudioSign.back,
            context.words.back,
            back,
          ),
    title: !two
        ? name
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              name,
              Text(
                facts,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.caption.copyWith(height: 1.2),
              ),
            ],
          ),
    actions: acts,
  );
}

/// The page of a talk: whose it is, its views, and the one that is open.
class _TalkPage extends StatelessWidget {
  const _TalkPage({
    required this.mark,
    this.side,
    required this.title,
    required this.facts,
    required this.views,
    required this.act,
    required this.back,
    required this.scroll,
    required this.body,
  });

  final Widget mark;
  final String title;
  final List<String> facts;
  final Widget? views, act;

  /// What the talk is about, beside it.
  final Widget? side;
  final VoidCallback? back;
  final bool scroll;
  final Widget body;

  _TalkPage beside(Widget? side) => _TalkPage(
    mark: mark,
    title: title,
    facts: facts,
    views: views,
    act: act,
    side: side,
    back: back,
    scroll: scroll,
    body: body,
  );

  @override
  Widget build(BuildContext context) => context.isPhone
      ? _Page(
          bar: _barOf(
            context,
            title: title,
            facts: facts.isEmpty ? null : facts.join(context.words.dot),
            back: back,
            acts: [?act],
          ),
          under: views,
          scroll: scroll,
          // The talk has its own room at the sides.
          bare: !scroll,
          body: body,
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: context.colors.page,
              child: LayoutBuilder(
                builder: (context, box) => Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: _Column.beside(context, box.maxWidth, 24),
                  ),
                  child: StintEdgeSigns(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 60),
                          child: Row(
                            spacing: 12,
                            children: [
                              if (back case final back?)
                                StintEdgeSign(
                                  sign: 10,
                                  atStart: true,
                                  child: context.kit.signButton(
                                    context,
                                    StudioSign.back,
                                    context.words.back,
                                    back,
                                  ),
                                ),
                              ExcludeSemantics(child: mark),
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Semantics(
                                      header: true,
                                      child: Text(
                                        title,
                                        style: context.type.title,
                                      ),
                                    ),
                                    if (facts.isNotEmpty) Facts(facts),
                                  ],
                                ),
                              ),
                              if (act case final act?)
                                StintEdgeSign(sign: 18, child: act),
                            ],
                          ),
                        ),
                        if (views case final views?)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: views,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              // A talk and what stands beside it are as wide as their head.
              child: LayoutBuilder(
                builder: (context, box) => Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: side == null
                        ? 0
                        : _Column.beside(context, box.maxWidth, 24) - 24,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _Page(scroll: scroll, bare: !scroll, body: body),
                      ),
                      if (side case final side?)
                        SizedBox(
                          width: 344,
                          child: PagePart(
                            child: StintEdgeSigns(
                              child: ColoredBox(
                                color: context.colors.page,
                                child: SingleChildScrollView(
                                  padding: const EdgeInsetsDirectional.only(
                                    top: 16,
                                    end: 24,
                                    bottom: 24,
                                  ),
                                  child: side,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
}

/// Marks what stands on white already: a group in it draws none of its own.
class _OnWhite extends InheritedWidget {
  const _OnWhite({
    this.side = _side,
    this.isSheet = false,
    required super.child,
  });

  /// The room at the sides of the white, which a line runs across.
  final double side;

  /// Whether the white is a sheet's, on which a group is a block of its own.
  final bool isSheet;

  static bool sheetOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OnWhite>()?.isSheet ?? false;

  static bool of(BuildContext context) => sideOf(context) != null;

  static double? sideOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OnWhite>()?.side;

  @override
  bool updateShouldNotify(_OnWhite oldWidget) =>
      side != oldWidget.side || isSheet != oldWidget.isSheet;
}

/// Whether a row stands in a list, which has the room at its sides.
class _InList extends InheritedWidget {
  const _InList({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InList>() != null;

  @override
  bool updateShouldNotify(_InList oldWidget) => false;
}

/// Marks a part of the page whose title stands over cards of their own.
class _OnGrey extends InheritedWidget {
  const _OnGrey({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OnGrey>() != null;

  @override
  bool updateShouldNotify(_OnGrey oldWidget) => false;
}

/// [child] over the margins of a phone's page, from edge to edge.
class _Across extends StatelessWidget {
  const _Across({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => context.isPhone && !_OnWhite.of(context)
      ? StintRow(
          reach: const EdgeInsets.symmetric(horizontal: _side),
          row: child,
        )
      : child;
}

/// What belongs together, on white under its title: across a phone's page, a
/// block on a wider one. On white already it stands under the title alone.
class _Block extends StatelessWidget {
  const _Block({
    this.title,
    this.end,
    this.padding = const EdgeInsets.all(_side),
    required this.child,
  });

  final String? title;
  final Widget? end;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bare = _OnWhite.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        if (title case final title?) _Title(title, end: end),
        if (bare)
          child
        else
          _Across(
            child: WeCard(
              style: WeStyle(padding: WidgetStatePropertyAll(padding)),
              child: _OnWhite(child: child),
            ),
          ),
      ],
    );
  }
}

/// A question, or what an agent put before Maya: a white card with round
/// corners in the page's margins, as a chat app's notices are.
class _Notice extends StatelessWidget {
  const _Notice({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => WeCard(
    inset: true,
    style: const WeStyle(padding: WidgetStatePropertyAll(EdgeInsets.zero)),
    child: StintRoom(
      padding: const EdgeInsets.all(_side),
      child: _OnWhite(child: child),
    ),
  );
}

/// The quiet line over a group, and what stands at its end.
class _Title extends StatelessWidget {
  const _Title(this.title, {this.end});

  final String title;
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    final style = context.type.secondary;
    return Padding(
      padding: EdgeInsets.symmetric(
        // Over a block it begins where the block's words do.
        horizontal: context.isPhone || _OnWhite.of(context) ? 0 : _side,
      ),
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: Semantics(header: true, child: Text(title, style: style)),
          ),
          if (end case final end?)
            DefaultTextStyle.merge(style: style, child: end),
        ],
      ),
    );
  }
}

/// A thin line between two parts, from where the words begin to the end of the
/// white they stand on.
class _Rule extends StatelessWidget {
  const _Rule({this.inset = 0, this.reach = true});

  final double inset;

  /// Whether what it stands in ends before the white does.
  final bool reach;

  @override
  Widget build(BuildContext context) {
    final line = Padding(
      padding: EdgeInsetsDirectional.only(start: inset),
      child: SizedBox(
        height: .5,
        child: ColoredBox(color: context.colors.line),
      ),
    );
    return reach
        ? StintRow(
            reach: EdgeInsetsDirectional.only(
              end: _OnWhite.sideOf(context) ?? 0,
            ),
            row: line,
          )
        : line;
  }
}
