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
        final body = under == null
            ? this.body
            : Padding(
                padding: EdgeInsets.only(top: phone ? 4 : 8),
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
                  : _FadesUnder(
                      child: SingleChildScrollView(
                        padding: margins.copyWith(
                          top: 12,
                          bottom: 32 + (footer == null ? foot : 0),
                        ),
                        child: body,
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
      title: Row(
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.secondary,
                      ),
                    ],
                  ),
          ),
        ],
      ),
      actions: acts,
    );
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
          height: 12,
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
