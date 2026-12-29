part of '../stint_lacquer.dart';

/// A page of the house. On a phone its name stands in the row of its keys; in a
/// wide window its head stays over it, and the brass line under that runs on from
/// the rack's. The page keeps to the middle of its room.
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

  /// How far the slot of a bare sign at the end of a head runs past the page's
  /// edge: the sign itself ends there, as a key with a face does.
  static double _past(Widget? key) =>
      key == null || key is LacquerButton ? 0 : 14;

  /// What it leaves free at its sides.
  static double sideOf(BuildContext context) =>
      LacquerSpacing.pageMargin(MediaQuery.sizeOf(context).width);

  @override
  Widget build(BuildContext context) {
    final phone = context.isPhone;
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
        final views = this.views == null
            ? null
            : Padding(
                padding: margins.copyWith(
                  top: phone ? 12 : 18,
                  bottom: phone ? 0 : 4,
                ),
                // The switch between the views stays the one it is where one of them scrolls
                // with its head and the other under it, so that its mark goes from name to name.
                child: KeyedSubtree(
                  key: GlobalObjectKey(context),
                  child: this.views!,
                ),
              );
        return ColoredBox(
          color: context.lacquerTheme.colors.background,
          child: RawAboveKeyboard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (phone)
                  _Strip(title: title, facts: facts, back: back, acts: acts)
                else
                  _Cornice(
                    padding: EdgeInsetsDirectional.only(
                      start: side,
                      end: side - _past(acts.lastOrNull),
                    ),
                    children: _head(context),
                  ),
                if (phone || !scroll) ?views,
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
                                  if (!phone) ?views,
                                  StintRoom(
                                    padding: margins.copyWith(
                                      top: phone ? 16 : 20,
                                      bottom: 48 + foot,
                                    ),
                                    child: body,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : StintRoom(
                          // What stands over it keeps its place as a list takes the board's.
                          padding: margins.copyWith(top: phone ? 12 : 20),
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

  /// A page's name, what is said of it over that, and what can be done with it at
  /// the end of the line.
  List<Widget> _head(BuildContext context) {
    final t = context.lacquerTheme;
    final name = t.textTheme.display.copyWith(fontSize: 27, height: 34 / 27);
    return [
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
              if (facts case final facts?)
                Text(
                  facts,
                  style: t.textTheme.secondary.copyWith(height: 18 / 13.5),
                ),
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
    ];
  }
}

/// The head over a page or the rack, and the brass band under it that runs through
/// the whole window.
class _Cornice extends StatelessWidget {
  const _Cornice({required this.padding, required this.children});

  final EdgeInsetsGeometry padding;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.lacquerTheme.headGround,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: padding.add(const EdgeInsets.only(top: 12, bottom: 8)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Row(spacing: LacquerSpacing.small, children: children),
          ),
        ),
        const LacquerFrameBand(),
      ],
    ),
  );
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
    final t = context.lacquerTheme;
    return ColoredBox(
      color: t.headGround,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 60),
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: 16 - (back == null ? 0 : 14),
                  end: 16 - _Page._past(acts.lastOrNull),
                ),
                child: Row(
                  spacing: LacquerSpacing.small,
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
                                  color: t.colors.text,
                                ),
                              ),
                            ),
                            if (facts case final facts?)
                              Text(
                                facts,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.textTheme.secondary,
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
            const LacquerFrameBand(),
          ],
        ),
      ),
    );
  }
}
