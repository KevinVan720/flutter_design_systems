part of '../stint_liquid_glass_design.dart';

/// How far a page's parts stand from the sides of the screen, in line with its title and its lists. A wide page's keep to 1200 in its middle.
EdgeInsets _sides(BuildContext context) => GlassListSection.marginOf(context);

/// How far the tab bar stands from the foot: into the home indicator where there is one, as on an iPhone, else 12.
double _footGap(EdgeInsets safe) => safe.bottom > 0 ? math.max(safe.bottom - 6, 12) : 12;

/// What floats over a page, and how much of it that takes at its top and its foot.
class _Room extends InheritedNotifier<ValueNotifier<double>> {
  const _Room({required this.top, required this.foot, required ValueNotifier<double> fieldHigh, required super.child}) : super(notifier: fieldHigh);

  final double top, foot;

  /// How high the field of a talk stands from the screen's foot, which tells it as it changes.
  ValueNotifier<double> get fieldHigh => notifier!;

  static _Room of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_Room>()!;

  @override
  bool updateShouldNotify(_Room oldWidget) => super.updateShouldNotify(oldWidget) || top != oldWidget.top || foot != oldWidget.foot;
}

/// Whether what is built here lies in a page's bar, on glass.
class _InBar extends InheritedWidget {
  const _InBar({required super.child});
  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_InBar>() != null;
  @override
  bool updateShouldNotify(_InBar old) => false;
}

/// Whether what is built here floats over the page: its buttons are glass there, and plain on a card.
class _Floats extends InheritedWidget {
  const _Floats({required super.child});
  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_Floats>() != null;
  @override
  bool updateShouldNotify(_Floats old) => false;
}

/// One of Stint's pages: what is on it scrolls under a bar at its top and, on a phone, under the places at its foot. A page that lies over
/// another ([back]) has none of those, so that they go with the page they are on.
class _Page extends StatefulWidget {
  const _Page({
    required this.title,
    this.facts,
    this.lead,
    this.mark,
    this.back,
    this.acts = const [],
    this.spot,
    this.views,
    this.scroll = true,
    this.fills = false,
    this.footer,
    this.talk = false,
    required this.body,
  });

  final String title;

  /// Words and a picture that go with the title.
  final String? facts;

  /// One quiet line right under the title, on its edge.
  final String? lead;
  final Widget? mark;
  final VoidCallback? back;

  /// What can be done, at the bar's end.
  final List<Widget> acts;

  /// Where the keys that a place shares with the others stand.
  final GlobalKey? spot;

  /// The page's views, which stay over it.
  final StudioViews? views;

  /// Whether the page scrolls its [body]. One that scrolls by itself may take the whole screen ([fills]), and leaves free what [_Room] says.
  final bool scroll, fills;

  /// What floats at the page's foot.
  final Widget? footer;

  /// Whether the page is a talk's: as Messages' white, not a list's grey.
  final bool talk;
  final Widget body;

  /// How high the control between a page's views is that floats over it.
  static const viewsHigh = 36.0;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  final _scroll = ScrollController();
  final _fieldHigh = ValueNotifier<double>(0);
  double _footerHigh = 0;
  _Told? _toTop;

  _Pair get _ground => widget.talk && !widget.scroll ? _Ink.talk : _Ink.ground;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _toTop?.removeListener(_up);
    _toTop = context.workspace.toTop..addListener(_up);
  }

  void _up() {
    if (!_scroll.hasClients || ModalRoute.isCurrentOf(context) == false) return;
    unawaited(_scroll.animateTo(0, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _toTop?.removeListener(_up);
    _scroll.dispose();
    _fieldHigh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = widget, media = MediaQuery.of(context), safe = media.padding, keys = media.viewInsets.bottom;
    final phone = context.isPhone, tabs = phone && page.back == null, sides = _sides(context);
    final bar = GlassNavigationBar.topOf(context) + GlassBarPlace.top.height;
    final top =
        bar +
        (page.views != null
            ? _Page.viewsHigh + 20
            : page.lead != null
            ? 0
            : 10);
    final foot = keys > 0
        ? keys
        : tabs
        ? _Foot.roomOf(context)
        : safe.bottom;
    // What scrolls here keeps its indicator between the bars.
    Widget under(Widget child) => MediaQuery(
      data: media.copyWith(padding: safe.copyWith(top: bar, bottom: foot)),
      child: child,
    );
    final Widget body;
    if (page.scroll) {
      body = Padding(
        padding: EdgeInsets.only(bottom: keys),
        child: under(
          SingleChildScrollView(
            controller: _scroll,
            padding: EdgeInsets.fromLTRB(sides.left, top, sides.right, (keys > 0 ? 0 : foot) + _footerHigh + 24),
            child: switch (page.lead) {
              final lead? => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(lead, style: context.kit.text(context).quiet),
                  ),
                  page.body,
                ],
              ),
              null => page.body,
            },
          ),
        ),
      );
    } else if (page.fills) {
      body = _Room(top: top, foot: foot, fieldHigh: _fieldHigh, child: page.body);
    } else {
      body = Padding(
        padding: EdgeInsets.fromLTRB(sides.left, top, sides.right, 0),
        child: under(page.body),
      );
    }
    return AnimatedContainer(
      duration: media.disableAnimations ? Duration.zero : const Duration(milliseconds: 200),
      color: _ground.at(context),
      child: Stack(
        children: [
          Positioned.fill(child: body),
          // Under a talk's bar and its views, and under its field, what scrolls melts into the page.
          if (page.fills || page.views != null) Positioned(top: 0, left: 0, right: 0, height: top, child: _Veil(_ground.at(context))),
          if (page.footer case final footer?)
            Positioned(
              left: sides.left,
              right: sides.right,
              bottom: keys > 0 ? keys + 12 : math.max(safe.bottom, 16),
              child: _Measured(
                onSize: (size) {
                  if (mounted && size.height + 16 != _footerHigh) setState(() => _footerHigh = size.height + 16);
                },
                child: _Floats(child: footer),
              ),
            ),
          Positioned(top: 0, left: 0, right: 0, child: _bar(context, large: page.back == null && page.mark == null)),
          if (page.views case final views?)
            Positioned(
              top: bar + 6,
              left: sides.left,
              right: sides.right,
              child: _Views(views, wide: phone, floats: true),
            ),
          if (tabs) Positioned(left: 0, right: 0, bottom: 0, child: _Foot(key: context.workspace._foot, scroll: page.scroll ? _scroll : null)),
        ],
      ),
    );
  }

  Widget _bar(BuildContext context, {required bool large}) {
    final page = widget;
    // The keys share one glass, search the last of them in every place; what isn't a sign stands beside it.
    bool finds(Widget act) => act is _SignKey && act.sign == CupertinoIcons.search;
    final search = page.acts.where(finds).firstOrNull ?? (page.back == null ? context.host.searchAct : null);
    final keys = [...page.acts.where((act) => !finds(act)), ?search].whereType<_OnBar>();
    final acts = <Widget>[
      if (keys.isNotEmpty) GlassButtonGroup(key: page.spot, items: [for (final key in keys) key.item(context)]),
      ...page.acts.where((act) => act is! _OnBar),
    ];
    return _InBar(
      child: GlassNavigationBar(
        title: Text(page.title),
        subtitle: stintText(page.facts),
        large: large,
        titleInRow: large,
        controller: page.scroll ? _scroll : null,
        scrollEdge: page.scroll && page.views == null,
        leading: [
          if (page.back case final back?)
            GlassButtonGroup(
              items: [GlassBarItem.back(onPressed: back, semanticLabel: context.words.back)],
            ),
        ],
        trailing: acts,
      ),
    );
  }
}

/// The page's own colour over what scrolls under a bar, thinning out towards the page.
class _Veil extends StatelessWidget {
  const _Veil(this.color, {this.foot = false});

  final Color color;

  /// Whether it is at the page's foot.
  final bool foot;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: foot ? Alignment.bottomCenter : Alignment.topCenter,
          end: foot ? Alignment.topCenter : Alignment.bottomCenter,
          colors: [color.withValues(alpha: foot ? .9 : .96), color.withValues(alpha: foot ? .7 : .86), color.withValues(alpha: 0)],
          stops: const [0, .6, 1],
        ),
      ),
    ),
  );
}

/// A phone's five places on glass, and the timer that runs over them, as a song plays over Music's.
class _Foot extends StatelessWidget {
  const _Foot({super.key, this.scroll});

  /// What scrolls under it: the bar gets small as one reads on, as Music's does.
  final ScrollController? scroll;

  /// The room it takes at the page's foot: the bar, the timer over it, and the gaps.
  static double roomOf(BuildContext context) => _footGap(MediaQuery.paddingOf(context)) + 62 + 8 + 48;

  static const _signs = {
    Place.today: CupertinoIcons.sun_max_fill,
    Place.tasks: CupertinoIcons.checkmark_circle_fill,
    Place.projects: CupertinoIcons.folder_fill,
    Place.chats: CupertinoIcons.chat_bubble_2_fill,
    Place.time: CupertinoIcons.clock_fill,
  };

  @override
  Widget build(BuildContext context) {
    final host = context.workspace, w = context.words;
    context.crew;
    const places = Place.tabs;
    return Padding(
      padding: EdgeInsets.fromLTRB(21, 0, 21, _footGap(MediaQuery.paddingOf(context))),
      child: GlassTabBar(
        semanticLabel: w.workspace,
        index: math.max(0, places.indexOf(host.shown.inBar)),
        onChanged: (i) => host.go(places[i]),
        controller: scroll,
        shrinksOnScroll: scroll != null,
        accessory: _Playing(key: host.timerSpot),
        tabs: [
          for (final place in places)
            GlassTab(
              label: w.nameOf(place),
              icon: GlassBadge(count: host.waitingIn(place), semanticLabel: host.waitingWords(place), place: GlassBadgePlace.icon, child: Icon(_signs[place])),
            ),
        ],
      ),
    );
  }
}

/// Tells its child's size after each layout that changes it.
class _Measured extends SingleChildRenderObjectWidget {
  const _Measured({required this.onSize, required super.child});
  final ValueChanged<Size> onSize;
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMeasured(onSize);
  @override
  void updateRenderObject(BuildContext context, _RenderMeasured renderObject) => renderObject.onSize = onSize;
}

class _RenderMeasured extends RenderProxyBox {
  _RenderMeasured(this._onSize);
  ValueChanged<Size> _onSize;
  Size? _told;

  // A new reader hears the size again, after the next layout.
  set onSize(ValueChanged<Size> value) {
    _onSize = value;
    _told = null;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    super.performLayout();
    final size = this.size;
    if (size == _told) return;
    _told = size;
    WidgetsBinding.instance.addPostFrameCallback((_) => _onSize(size));
  }
}

