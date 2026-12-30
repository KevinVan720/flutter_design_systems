part of '../stint_gloss.dart';

/// A page of the window. On a phone its name stands in the bar over it; under the
/// toolbar its head is its first line. In a wide window it keeps to the middle of
/// its room. A task that opens beside its list slides out as a drawer.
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
      GlossSpacing.pageMargin(MediaQuery.sizeOf(context).width);

  @override
  Widget build(BuildContext context) {
    final phone = context.isPhone;
    return LayoutBuilder(
      builder: (context, box) {
        final drawer =
            !phone &&
            title == context.words.taskDetail &&
            box.maxWidth < context.device.pageRoom - 1;
        // A chat with nothing beside it is one column, its head too.
        final alone = PageColumn.widthOf(context) != null;
        final side = drawer
            ? 22.0
            : math.max(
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
                  top: phone ? 12 : 14,
                  bottom: phone ? 0 : 2,
                ),
                // The switch between the views stays the one it is where one of them scrolls
                // with its head and the other under it, so that its mark goes from name to name.
                child: KeyedSubtree(
                  key: GlobalObjectKey(context),
                  child: this.views!,
                ),
              );
        final head = Padding(
          padding: margins.copyWith(top: drawer ? 10 : 20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(spacing: GlossSpacing.small, children: _head(context)),
          ),
        );
        final page = RawAboveKeyboard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (phone)
                _Barred(
                  child: _Strip(
                    title: title,
                    facts: facts,
                    back: back,
                    acts: acts,
                  ),
                )
              else if (!scroll)
                head,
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
                                if (!phone) ...[head, ?views],
                                Padding(
                                  padding: margins.copyWith(
                                    top: phone ? 16 : 18,
                                    bottom: 48 + foot,
                                  ),
                                  child: body,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : Padding(
                        // What stands over it keeps its place as a list takes the board's.
                        padding: margins.copyWith(top: phone ? 12 : 18),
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
        );
        return _Ground(child: drawer ? _Drawer(child: page) : page);
      },
    );
  }

  /// A page's name, what is said of it over that, and what can be done with it at
  /// the end of the line.
  List<Widget> _head(BuildContext context) {
    final t = context.glossTheme;
    final name = t.textTheme.headline;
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
                Text(facts, style: t.textTheme.secondary),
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

/// The porcelain every page is laid on, with the theme's texture.
class _Ground extends StatelessWidget {
  const _Ground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme;
    return t.pageTexture.page(t.colors.page, child);
  }
}

/// What slides out from under the window's page: lower than it, in its shade along
/// the side it came from.
class _Drawer extends StatelessWidget {
  const _Drawer({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme, c = t.colors;
    final day = c.brightness == Brightness.light;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final corners = BorderRadiusDirectional.horizontal(
      end: Radius.circular(t.corner(16)),
    ).resolve(Directionality.of(context));
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 10, end: 14, bottom: 12),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: corners,
          border: Border.all(color: c.barEdge),
        ),
        child: ClipRRect(
          borderRadius: corners,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color.lerp(c.page, c.barBottom, day ? .8 : .5),
            ),
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                child,
                // The shade of the page it lies under.
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  width: 16,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RawLinearGradient(
                          begin: rtl
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          end: rtl
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                          colors: [
                            c.shadow.withValues(alpha: day ? .26 : .6),
                            c.shadow.withValues(alpha: 0),
                          ],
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
    final t = context.glossTheme;
    return GlossBar(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 60),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  spacing: GlossSpacing.small,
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
                                style: t.textTheme.title,
                              ),
                            ),
                            if (facts case final facts?)
                              Text(
                                facts,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _small(t),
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
          ],
        ),
      ),
    );
  }
}
