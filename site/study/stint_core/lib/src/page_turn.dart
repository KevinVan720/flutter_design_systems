import 'package:flutter/widgets.dart';

import 'closes_with_escape.dart';
import 'models.dart' show Place;
import 'studio/studio.dart' show StudioScope;

/// The page in the app's body, and how the next one takes its place.
///
/// From one page to the next there is no third. What is opened from a page comes
/// in over that page, though it belongs to another place, and what lies between
/// the two, a board or a list, is never seen: see [OpensOver].
class PageTurn extends StatefulWidget {
  /// [child] is the page.
  const PageTurn({super.key, required this.child});

  /// The page.
  final Widget child;

  static _PageTurnState? _of(BuildContext context) =>
      context.findAncestorStateOfType<_PageTurnState>();

  // Whether what [context] builds is on its way out, under or before another
  // page.
  static bool _hasLeft(BuildContext context) {
    final page = context.findAncestorWidgetOfExactType<_Kept>()?.page;
    final turn = _of(context);
    if (turn == null || page == null) return false;
    return !Widget.canUpdate(turn._page, page) &&
        !(turn._goesBack && Widget.canUpdate(turn._under!, page));
  }

  @override
  State<PageTurn> createState() => _PageTurnState();
}

class _PageTurnState extends State<PageTurn> {
  late Widget _page = widget.child;

  // The page that [_page] took the place of, for the frame in which it does.
  Widget? _before;

  // What stands over the page it was opened from, that page, and whether it is
  // on its way back to it.
  _OpensOverState? _over;
  Widget? _under;
  bool _goesBack = false;

  // Each page keeps what it holds as it goes under another and comes back.
  final _keys = <Object, GlobalKey<_KeptState>>{};

  Object _name(Widget page) => (page.runtimeType, page.key);

  Widget _kept(Widget page) =>
      _Kept(key: _keys[_name(page)] ??= GlobalKey(), page: page);

  @override
  void didUpdateWidget(PageTurn old) {
    super.didUpdateWidget(old);
    final page = widget.child, under = _under;
    if (Widget.canUpdate(_page, page)) {
      _page = page;
      _goesBack = false;
      return;
    }
    if (under != null && Widget.canUpdate(under, page)) {
      if (_goesBack || _over!.widget.leadsBack?.call() == true) {
        _goesBack = true;
        _under = page;
        _over!._uncover(_kept(page));
        return;
      }
      // It shows something else than it did, and begins with that.
      _keys.remove(_name(page));
    }
    _before = _page;
    _page = page;
    _over = _under = null;
    _goesBack = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => _before = null);
  }

  // The page that [over], opened in [place], comes in over; null where that isn't
  // the whole page, or none was left for it. In a window that got narrower the
  // page left is the same place, with its list beside it: under what is open
  // there it would lie inside itself.
  Widget? _pageUnder(_OpensOverState over, Widget place) {
    final before = _before;
    if (before == null || !Widget.canUpdate(_page, place)) return null;
    final now = _placeIn(context);
    if (now != null && _keys[_name(before)]?.currentState?._place == now) {
      return null;
    }
    _over = over;
    _under = before;
    return _kept(before);
  }

  // [over] has the list of its own place under it from now on.
  void _letGo(_OpensOverState over) {
    if (_over == over) _over = _under = null;
  }

  // What [over] had opened is gone. Whether the page under it is the page now.
  bool _isBack(_OpensOverState over) {
    if (_over != over || !_goesBack) {
      _letGo(over);
      return false;
    }
    setState(() {
      _page = _under!;
      _over = _under = null;
      _goesBack = false;
    });
    return true;
  }

  @override
  Widget build(BuildContext context) => _kept(_page);
}

// The place the app is at; null outside the studio.
Place? _placeIn(BuildContext context) =>
    context.getInheritedWidgetOfExactType<StudioScope>()?.notifier!.c.place;

class _Kept extends StatefulWidget {
  const _Kept({super.key, required this.page});

  final Widget page;

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> {
  Place? _place;

  @override
  Widget build(BuildContext context) {
    final turn = PageTurn._of(context)!;
    final next = turn._goesBack ? turn._under! : turn._page;
    if (_place == null || Widget.canUpdate(next, widget.page)) {
      _place = _placeIn(context);
    }
    return PlaceOfPage(_place, child: widget.page);
  }
}

/// The place the page round it belongs to. On its way out a page is still of its
/// own, where the app is at the next one.
class PlaceOfPage extends InheritedWidget {
  /// [child] belongs to [place].
  const PlaceOfPage(this.place, {super.key, required super.child});

  /// The place; null outside the studio.
  final Place? place;

  /// The place of the page round [context], or null where there is none.
  static Place? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PlaceOfPage>()?.place;

  @override
  bool updateShouldNotify(PlaceOfPage old) => place != old.place;
}

/// Builds with the ID of what is open in a place, again with every change of
/// [changes]. A page on its way out keeps what was open in it.
class WhatIsOpen extends StatefulWidget {
  /// [builder] is given what [opened] says.
  const WhatIsOpen({
    super.key,
    required this.changes,
    required this.opened,
    required this.builder,
  });

  /// What tells of a change.
  final Listenable changes;

  /// The ID of what is open, or null.
  final String? Function() opened;

  /// Builds the place.
  final Widget Function(BuildContext context, String? id) builder;

  @override
  State<WhatIsOpen> createState() => _WhatIsOpenState();
}

class _WhatIsOpenState extends State<WhatIsOpen> {
  String? _id;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.changes,
    builder: (context, _) {
      if (!PageTurn._hasLeft(context)) _id = widget.opened();
      return widget.builder(context, _id);
    },
  );
}

/// The list of a place, and over it what is opened, in a navigator of their own.
///
/// What was opened from a page of another place comes in over that page
/// ([PageTurn]), and has the list under it once it stands there; with [leadsBack]
/// it keeps that page and uncovers it as it leaves. What is open from the start
/// stands there at once.
class OpensOver extends StatefulWidget {
  /// [page] over [list] while something is [opened].
  const OpensOver({
    super.key,
    required this.place,
    this.navigator,
    required this.opened,
    this.elsewhere = false,
    this.leadsBack,
    required this.close,
    required this.route,
    required this.list,
    required this.page,
  });

  /// The place this is all of, as the app's body has it.
  final Widget place;

  /// The key of the navigator, where the look asks it for something.
  final GlobalKey<NavigatorState>? navigator;

  /// The ID of what is open over the list, or null.
  final String? opened;

  /// Whether what was open is still, but beside the list now: it goes from over it
  /// without a movement.
  final bool elsewhere;

  /// Whether the page that takes the place of this one is the one that was left
  /// for it. Null where what is opened leads back to the list.
  final bool Function()? leadsBack;

  /// Closes what is open.
  final VoidCallback close;

  /// The look's way from page to page.
  final Route<void> Function(WidgetBuilder builder) route;

  /// The list.
  final WidgetBuilder list;

  /// What is open, by its ID.
  final Widget Function(BuildContext context, String id) page;

  @override
  State<OpensOver> createState() => _OpensOverState();
}

class _OpensOverState extends State<OpensOver> {
  late final _navigator = widget.navigator ?? GlobalKey<NavigatorState>();

  // Both routes are built again with it.
  final _changes = _Changes();

  _PageTurnState? _turn;

  // The page what is opened comes in over, in the place of the list.
  Widget? _under;

  // While it leaves, a page still shows what it showed.
  late String? _id = widget.opened;
  Route<void>? _route;
  bool _due = false;

  @override
  void initState() {
    super.initState();
    if (widget.opened == null) return;
    _turn = PageTurn._of(context);
    _under = _turn?._pageUnder(this, widget.place);
    if (_under != null) _syncAfterFrame();
  }

  @override
  void didUpdateWidget(OpensOver old) {
    super.didUpdateWidget(old);
    _id = widget.opened ?? _id;
    if (widget.opened != null) _stands();
    _changes.tell();
    if ((widget.opened == null) != (_route == null)) _syncAfterFrame();
  }

  @override
  void dispose() {
    _turn?._letGo(this);
    _changes.dispose();
    super.dispose();
  }

  void _uncover(Widget page) {
    _under = page;
    _changes.tell();
  }

  void _syncAfterFrame() {
    if (_due) return;
    _due = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _due = false;
      if (mounted) _sync();
    });
  }

  void _sync() {
    final route = _route;
    if (widget.opened != null) {
      if (route != null) return;
      _navigator.currentState!.push(_open());
      if (_route case final TransitionRoute<void> route) {
        route.animation!.addStatusListener((_) => _stands());
      }
      return _stands();
    }
    if (route == null) return;
    _route = null;
    // Under another route, or with a step back of its own, it has no movement to
    // show.
    if (widget.elsewhere || !route.isCurrent || route.willHandlePopInternally) {
      route.navigator?.removeRoute(route);
    } else {
      route.navigator?.pop();
    }
    if (route is! TransitionRoute<void>) _left();
  }

  Route<void> _open() {
    final route = _route = widget.route(
      (_) => ListenableBuilder(
        listenable: _changes,
        builder: (context, _) => ClosesWithEscape(
          close: () => _navigator.currentState?.maybePop(),
          child: KeyedSubtree(
            key: ValueKey(_id),
            child: widget.page(context, _id!),
          ),
        ),
      ),
    );
    route.popped.whenComplete(() {
      if (!identical(_route, route)) return;
      _route = null;
      if (mounted && widget.opened != null) widget.close();
    });
    if (route is TransitionRoute<void>) route.completed.whenComplete(_left);
    return route;
  }

  // Once it stands there, the list is under it, for the way back.
  void _stands() {
    final route = _route;
    if (!mounted || _under == null || widget.leadsBack != null) return;
    if (route == null ||
        route is TransitionRoute<void> && !route.animation!.isCompleted) {
      return;
    }
    _under = null;
    _turn!._letGo(this);
    _changes.tell();
  }

  // What was opened is gone.
  void _left() {
    if (!mounted || _under == null || _route != null) return;
    if (_turn!._isBack(this)) return;
    _under = null;
    _changes.tell();
  }

  @override
  Widget build(BuildContext context) => NavigatorPopHandler<void>(
    onPopWithResult: (_) => _navigator.currentState?.maybePop(),
    // The routes keep nodes of their own, as the app's navigator's do. Under a
    // container that merges, a route's node comes only when a list opens over it,
    // and on the web the field's input moves into it and loses the focus the tap
    // just gave it.
    child: Semantics(
      explicitChildNodes: true,
      child: Navigator(
        key: _navigator,
        onGenerateInitialRoutes: (_, _) => [
          PageRouteBuilder<void>(
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
            pageBuilder: (_, _, _) => ListenableBuilder(
              listenable: _changes,
              builder: (context, _) => switch (_under) {
                final page? when widget.opened != null || _turn!._goesBack =>
                  page,
                _ => widget.list(context),
              },
            ),
          ),
          if (_id != null && _under == null) _open(),
        ],
      ),
    ),
  );
}

class _Changes extends ChangeNotifier {
  void tell() => notifyListeners();
}
