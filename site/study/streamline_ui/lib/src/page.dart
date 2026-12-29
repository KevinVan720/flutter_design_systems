part of '../stint_streamline.dart';

/// One of Stint's pages: its name in the line of its keys on the bar, its views
/// under it, and what it holds.
class _Page extends StatelessWidget {
  const _Page({
    required this.title,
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
  static double sideOf(BuildContext context) => context.isPhone ? 16 : 28;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, box) => _build(context, box.maxWidth));

  Widget _build(BuildContext context, double width) {
    final wide = !context.isPhone;
    // What a page holds is at most as wide as [_pageWidth].
    final least = sideOf(context);
    // A chat on its own is as wide as its talk, its bar's words too.
    final column = PageColumn.widthOf(context);
    final most = column == null ? _pageWidth : column - 2 * least;
    final side = math.max(least, ((width - most) / 2).floorToDouble());
    final margins = EdgeInsets.symmetric(horizontal: side);
    final media = MediaQuery.of(context);
    final foot = 24 + (footer == null ? media.padding.bottom : 0.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StreamlineAppBar(
          automaticallyImplyLeading: false,
          titleSpacing: side,
          leading: switch (back) {
            final back? => Padding(
              // The bar begins 10 in, the arrow a little within its key.
              padding: EdgeInsetsDirectional.only(
                start: math.max(0, side - 20),
              ),
              child: _Tool(
                StreamlineIcons.back,
                label: context.words.back,
                onPressed: back,
              ),
            ),
            null => null,
          },
          title: _name(context),
          actions: [
            ...acts,
            // The bar ends 12 in, after a gap of 6.
            if (side > 18) SizedBox(width: side - 18),
          ],
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The views stand still over a page that scrolls.
                if (views case final views?)
                  Padding(
                    padding: margins.copyWith(top: 14, bottom: 12),
                    child: views,
                  )
                else
                  SizedBox(height: scroll ? 0 : (wide ? 20 : 14)),
                Expanded(
                  child: scroll
                      ? StandsAtItsEnd(
                          child: SingleChildScrollView(
                            key: context.scrollKey,
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: margins.copyWith(
                              top: views != null ? 4 : (wide ? 20 : 14),
                              bottom: foot,
                            ),
                            child: InsidePage(child: body),
                          ),
                        )
                      : Padding(
                          padding: margins,
                          child: column == null
                              ? body
                              : _PageSide(side, child: body),
                        ),
                ),
              ],
            ),
          ),
        ),
        if (footer case final footer?)
          Padding(
            padding: margins.copyWith(
              top: 10,
              bottom: math.max(14, media.padding.bottom + 6),
            ),
            child: footer,
          ),
      ],
    );
  }

  Widget _name(BuildContext context) {
    final type = context.look.textTheme;
    final small = back != null || mark != null;
    // Drawn in capitals, heard as it is written.
    Widget name(TextStyle style) {
      final words = context.capitals(title);
      return Semantics(
        label: title,
        excludeSemantics: true,
        child: StintTitle(
          words,
          style: streamlineScriptStyle(style, words),
          alignment: AlignmentDirectional.centerStart,
        ),
      );
    }

    final style = type.title.copyWith(color: context.colors.ink);
    if (!small && facts == null) {
      return name(
        style.copyWith(fontSize: context.isPhone ? 20 : 22, letterSpacing: 1.6),
      );
    }
    return Row(
      spacing: 12,
      children: [
        // The line of the keys is as high as they are.
        if (mark case final mark?) MediaQuery.withNoTextScaling(child: mark),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              name(style.copyWith(fontSize: 17, letterSpacing: 1)),
              if (facts case final facts? when !largeText(context))
                Text(
                  facts,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.small.copyWith(
                    color: context.colors.inkSoft,
                    letterSpacing: 0,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A name over what it stands for, and a word at its end.
class _Head extends StatelessWidget {
  const _Head(this.title, {this.end});

  final String title;
  final Widget? end;

  @override
  Widget build(BuildContext context) => StreamlineSectionHeader(
    title: title,
    trailing: switch (end) {
      final end? => DefaultTextStyle.merge(
        style: context.kit
            .text(context)
            .small
            .copyWith(color: context.colors.inkSoft),
        child: end,
      ),
      null => null,
    },
  );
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
      _Head(title, end: end),
      child,
    ],
  );
}

/// The room at the sides of a chat that is one column in the middle of its page:
/// its talk scrolls from there, too.
class _PageSide extends InheritedWidget {
  const _PageSide(this.side, {required super.child});

  final double side;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PageSide>()?.side ??
      _Page.sideOf(context);

  @override
  bool updateShouldNotify(_PageSide old) => side != old.side;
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
    final side = _PageSide.of(context), phone = context.isPhone;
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
              Expanded(child: ClipRect(child: talk)),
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
