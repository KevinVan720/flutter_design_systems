part of '../stint_studio.dart';

/// The desk's brushed metal under a page.
class _Metal extends StatelessWidget {
  const _Metal({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.studioTheme.colors;
    return StudioSurface(
      decoration: StudioDecoration(
        fill: c.panel,
        fillLow: c.panelLow,
        depth: StudioDepth.level,
        radius: 0,
        brushed: true,
      ),
      child: StudioGroundScope(ground: StudioGround.chassis, child: child),
    );
  }
}

/// A page on the desk. On a phone its name stands in the row of its keys over
/// it; beside the session its head is the page's first line. In a wide window it
/// keeps to the middle of its room.
class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    this.facts,
    this.back,
    this.acts = const [],
    this.views,
    this.scroll = true,
    this.footer,
    required this.body,
  });

  final String title;

  /// What is said of it in small letters.
  final String? facts;
  final VoidCallback? back;
  final List<Widget> acts;

  /// The views of the page, under its head.
  final Widget? views;
  final bool scroll;

  final Widget? footer;
  final Widget body;

  /// The most a page takes.
  static const measure = 1136.0;

  /// What it leaves free at its sides.
  static double sideOf(BuildContext context) =>
      StudioSpacing.pageMargin(MediaQuery.sizeOf(context).width);

  @override
  Widget build(BuildContext context) {
    final phone = context.isPhone;
    // The switch between the views stays the one it is where one of them scrolls
    // with its head and the other under it, so that its mark goes from name to name.
    final views = this.views == null
        ? null
        : KeyedSubtree(key: GlobalObjectKey(context), child: this.views!);
    return LayoutBuilder(
      builder: (context, box) {
        // A chat with nothing beside it is one column, its head too.
        final alone = PageColumn.widthOf(context) != null;
        final side = math.max(
          sideOf(context),
          ((box.maxWidth - (alone ? context.kit.talkWidth : measure)) / 2)
              .floorToDouble(),
        );
        final margins = EdgeInsets.symmetric(horizontal: side);
        final foot = footer == null
            ? MediaQuery.paddingOf(context).bottom
            : 0.0;
        final over = [
          if (!phone)
            Padding(
              padding: margins.copyWith(top: 20, bottom: 14),
              child: _Head(title: title, facts: facts, back: back, acts: acts),
            ),
          if (views case final views?)
            Padding(
              padding: margins.copyWith(
                top: phone ? 8 : 0,
                bottom: phone ? 0 : 16,
              ),
              child: views,
            ),
        ];
        return _Metal(
          child: RawAboveKeyboard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (phone) ...[
                  _Strip(title: title, facts: facts, back: back, acts: acts),
                  ...over,
                ] else if (!scroll)
                  ...over,
                Expanded(
                  child: scroll
                      ? StandsAtItsEnd(
                          child: SingleChildScrollView(
                            key: context.scrollKey,
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            child: InsidePage(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (!phone) ...over,
                                  Padding(
                                    padding: margins.copyWith(
                                      top: phone ? 16 : 0,
                                      bottom: 40 + foot,
                                    ),
                                    child: body,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : Padding(
                          padding: margins.copyWith(top: phone ? 12 : 0),
                          child: body,
                        ),
                ),
                if (footer case final footer?)
                  Padding(
                    padding: margins.copyWith(
                      top: 12,
                      bottom: 16 + MediaQuery.paddingOf(context).bottom,
                    ),
                    child: footer,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A page's name, what is said of it over that, and what can be done with it at
/// the end of the line.
class _Head extends StatelessWidget {
  const _Head({
    required this.title,
    required this.facts,
    required this.back,
    required this.acts,
  });

  final String title;
  final String? facts;
  final VoidCallback? back;
  final List<Widget> acts;

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme;
    final name = t.textTheme.headline.copyWith(color: t.colors.legend);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        spacing: StudioSpacing.medium,
        children: [
          if (back case final back?)
            context.kit.signButton(
              context,
              StudioSign.back,
              context.words.back,
              back,
            ),
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  if (facts case final facts?) StudioLegend(Text(facts)),
                  Semantics(
                    header: true,
                    // One word is set smaller rather than broken.
                    child: title.contains(' ')
                        ? Text(title, style: name)
                        : StintTitle(title, style: name),
                  ),
                ],
              ),
            ),
          ),
          ...acts,
        ],
      ),
    );
  }
}

/// The strip over a phone's page: the way back, the page's name and its keys in
/// one row.
class _Strip extends StatelessWidget {
  const _Strip({
    required this.title,
    required this.facts,
    required this.back,
    required this.acts,
  });

  final String title;
  final String? facts;
  final VoidCallback? back;
  final List<Widget> acts;

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme;
    return StudioSurface(
      decoration: StudioDecoration(
        fill: t.colors.bar,
        fillLow: t.colors.barLow,
        depth: StudioDepth.level,
        radius: 0,
        brushed: true,
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 60),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  spacing: StudioSpacing.small,
                  children: [
                    if (back case final back?)
                      context.kit.signButton(
                        context,
                        StudioSign.back,
                        context.words.back,
                        back,
                      ),
                    Expanded(
                      child: MergeSemantics(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: StintTitle(
                                title,
                                style: t.textTheme.title.copyWith(
                                  color: t.colors.legend,
                                ),
                              ),
                            ),
                            if (facts case final facts?)
                              Text(
                                facts,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.textTheme.caption.copyWith(
                                  color: t.colors.legendMuted,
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
            const StudioGroove(),
          ],
        ),
      ),
    );
  }
}
