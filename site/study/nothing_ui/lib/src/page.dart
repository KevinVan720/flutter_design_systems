part of '../stint_nothing.dart';

/// One of Stint's pages: its name and its buttons in one line, what stays under
/// them, and the page itself, in the middle of a wide window.
class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    this.facts,
    this.mark,
    this.back,
    this.acts = const [],
    this.under,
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

  /// The page's views, which stay while it scrolls.
  final Widget? under;
  final bool scroll;
  final Widget? footer;
  final Widget body;

  /// The room at the page's sides.
  static double sideOf(BuildContext context) => context.isPhone ? 12 : 32;

  static const measure = nothingPageWidth;

  @override
  Widget build(BuildContext context) {
    final phone = context.isPhone, side = sideOf(context);
    final foot = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, box) {
        final margins = EdgeInsets.symmetric(
          horizontal: math.max(
            side,
            ((box.maxWidth - measure) / 2).floorToDouble(),
          ),
        );
        // It begins on one line, whether it scrolls or not.
        final top =
            (scroll ? 0.0 : 12.0) + (under == null ? 0.0 : (phone ? 4.0 : 8.0));
        final body = top == 0
            ? this.body
            : Padding(
                padding: EdgeInsets.only(top: top),
                child: this.body,
              );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // On a desk the name stands on the line of Stint's own.
            if (!phone) const SizedBox(height: 10),
            _bar(context),
            if (under case final under?)
              Padding(padding: margins, child: under),
            Expanded(
              child: !scroll
                  ? Padding(padding: margins, child: body)
                  : FadesUnder(
                      ground: context.colors.page,
                      height: 12,
                      child: StandsAtItsEnd(
                        child: SingleChildScrollView(
                          key: context.scrollKey,
                          padding: margins.copyWith(
                            top: 12,
                            bottom: 32 + (footer == null ? foot : 0),
                          ),
                          child: InsidePage(child: body),
                        ),
                      ),
                    ),
            ),
            if (footer case final footer?)
              Padding(
                padding: margins.copyWith(top: 8, bottom: 12 + foot),
                child: footer,
              ),
          ],
        );
      },
    );
  }

  Widget _bar(BuildContext context) {
    final type = context.look.textTheme;
    final own = back != null || mark != null;
    final name = StintTitle(title);
    return NothingAppBar(
      automaticallyImplyLeading: false,
      leading: back == null
          ? null
          : _Tool(
              NothingIcons.back,
              label: context.words.back,
              onPressed: back,
              plain: true,
            ),
      // The page's own name is large, the name of a thing on it is not.
      style: NothingStyle(
        textStyle: WidgetStatePropertyAll(
          own
              ? NothingTextTheme.sized(type.headline, 22)
              : context.isPhone
              ? type.headline
              : type.display,
        ),
      ),
      title: Padding(
        // The buttons stand 8 apart. Words keep twice that from them.
        padding: EdgeInsetsDirectional.only(end: acts.isEmpty ? 0 : 8),
        child: Row(
          spacing: 12,
          children: [
            ?mark,
            Expanded(
              child: facts == null
                  ? name
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        name,
                        Text(
                          facts!,
                          // Large words go on under each other.
                          maxLines: largeText(context) ? 2 : 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.secondary,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
      actions: acts,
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
      NothingSectionHeader(title: Text(title), trailing: end),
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
              Expanded(
                child: FadesUnder(
                  ground: context.colors.page,
                  height: 12,
                  child: talk,
                ),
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
