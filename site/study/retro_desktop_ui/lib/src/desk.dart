part of '../stint_retro_desktop.dart';

/// The desk of a wide screen: the list of places, the page that was opened last
/// and a talk, each in a window. The talk's floats over the page's, so that both
/// stay in view; a press on either makes it the one worked in. A window goes
/// where it is pulled by its title, and is as large as its corner is pulled.
class _Desk extends StatefulWidget {
  const _Desk(this.host);

  final _WorkspaceState host;

  /// How far the windows stand from the desk's edges, and from each other.
  static const edge = 12.0;

  @override
  State<_Desk> createState() => _DeskState();
}

class _DeskState extends State<_Desk> {
  _WorkspaceState get host => widget.host;
  StintController get c => host.c;

  /// The page behind a talk, and the talk behind a page: the controller keeps
  /// only the one in front.
  (Place, String?) page = (Place.today, null);
  String? talk;

  /// Where a window was pulled to, from where it opens.
  Rect? pageAt, talkAt;

  bool get talking => c.place == Place.chats;

  void _toPage() => switch (page) {
    (Place.projects, final project?) => c.showProject(project),
    (final place, _) => c.navigate(place),
  };

  void _toTalk() {
    c.navigate(Place.chats);
    c.openChat(talk);
  }

  void _shutTalk() => setState(() {
    talk = null;
    talkAt = null;
    if (talking) _toPage();
  });

  @override
  Widget build(BuildContext context) {
    if (talking) {
      talk = c.openedChat ?? 'new';
    } else {
      page = (c.place, c.openedProject);
    }
    return LayoutBuilder(
      builder: (context, box) {
        const edge = _Desk.edge;
        final desk = box.biggest;
        final list = _SideList.widthOf(context);
        // The page takes what a window of 1440 leaves it, and no more.
        final wide = math.min(1440.0, desk.width) - 3 * edge - list;
        // The list and the page together stand in the middle.
        final start = math
            .max(edge, (desk.width - list - edge - wide) / 2)
            .floorToDouble();
        final pageOpens = Rect.fromLTWH(
          start + list + edge,
          edge,
          wide,
          desk.height - 2 * edge,
        );
        final large = MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4);
        final size = Size(
          (440 * large).roundToDouble(),
          math.min(680, desk.height - 2 * edge - 40),
        );
        // Beside the page where there is room, else over its corner.
        final beside = pageOpens.right + edge;
        final talkOpens = beside + size.width + edge <= desk.width
            ? Offset(beside, edge) & size
            : Offset(
                    desk.width - edge - size.width,
                    desk.height - edge - size.height,
                  ) &
                  size;
        return Stack(
          children: [
            // Notices stand in the middle of the page.
            for (final (edge, room) in [
              (RawKeepClearEdge.start, pageOpens.left),
              (RawKeepClearEdge.end, desk.width - pageOpens.right),
            ])
              PositionedDirectional(
                start: edge == RawKeepClearEdge.start ? 0 : null,
                end: edge == RawKeepClearEdge.end ? 0 : null,
                top: 0,
                bottom: 0,
                width: room,
                child: IgnorePointer(
                  child: RawToasterKeepClear(
                    edge: edge,
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            PositionedDirectional(
              start: start,
              top: edge,
              width: list,
              child: _Hug(
                most: desk.height - 2 * edge,
                // Tab goes through it in one piece.
                child: StintGroup(child: const _SideList()),
              ),
            ),
            _Placed(
              key: const ValueKey('page'),
              desk: desk,
              opens: pageOpens,
              at: pageAt,
              front: !talking,
              least: const Size(620, 320),
              onMoved: (at) => setState(() => pageAt = at),
              onFront: _toPage,
              child: StintPane.body(
                place: page.$1,
                child: host._pageOf(page.$1, page.$2),
              ),
            ),
            // A talk stays over the page, whichever is worked in.
            if (talk case final id?)
              _Placed(
                key: const ValueKey('talk'),
                desk: desk,
                opens: talkOpens,
                at: talkAt,
                front: talking,
                least: const Size(360, 320),
                onMoved: (at) => setState(() => talkAt = at),
                onFront: _toTalk,
                onClose: _shutTalk,
                // What is in it goes by the window's width, not the desk's.
                small: true,
                child: StintPane.side(
                  child: KeyedSubtree(
                    key: ValueKey(id),
                    child: switch (host.crew.chatOf(id)) {
                      final talk? => ChatPage(talk),
                      null => const NewChat(),
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Gives a window the height its list needs, and no more than [most]. A window
/// by itself takes all it is offered.
class _Hug extends SingleChildRenderObjectWidget {
  const _Hug({required this.most, required Widget super.child});

  final double most;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHug(most);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderHug renderObject,
  ) => renderObject.most = most;
}

class _RenderHug extends RenderProxyBox {
  _RenderHug(this._most);

  double _most;
  set most(double value) {
    if (value == _most) return;
    _most = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child!;
    final free = constraints.copyWith(minHeight: 0, maxHeight: double.infinity);
    child.layout(free, parentUsesSize: true);
    if (child.size.height > _most) {
      child.layout(free.tighten(height: _most), parentUsesSize: true);
    }
    size = child.size;
  }
}

/// A window where it was put on the desk.
class _Placed extends StatefulWidget {
  const _Placed({
    super.key,
    required this.desk,
    required this.opens,
    required this.at,
    required this.front,
    required this.least,
    required this.onMoved,
    required this.onFront,
    this.onClose,
    this.small = false,
    required this.child,
  });

  final Size desk;

  /// Where it opens, and where it was pulled to since, from the start.
  final Rect opens;
  final Rect? at;

  final bool front, small;
  final Size least;
  final ValueChanged<Rect> onMoved;
  final VoidCallback onFront;
  final VoidCallback? onClose;
  final Widget child;

  @override
  State<_Placed> createState() => _PlacedState();
}

class _PlacedState extends State<_Placed> {
  Rect? from;
  Offset pulled = Offset.zero;
  bool sizing = false;

  /// [at], with its title still in reach.
  Rect _kept(Rect at) {
    final desk = widget.desk;
    final width = math.min(at.width, desk.width),
        height = math.min(at.height, desk.height);
    return Rect.fromLTWH(
      at.left.clamp(120 - width, desk.width - 120).roundToDouble(),
      at.top.clamp(0, math.max(0, desk.height - 40)).roundToDouble(),
      width.roundToDouble(),
      height.roundToDouble(),
    );
  }

  Rect get at => _kept(widget.at ?? widget.opens);

  void _start({required bool sizing}) {
    from = at;
    pulled = Offset.zero;
    this.sizing = sizing;
    if (!widget.front) widget.onFront();
  }

  void _pull(DragUpdateDetails details) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    pulled += Offset(
      rtl ? -details.delta.dx : details.delta.dx,
      details.delta.dy,
    );
    final from = this.from!;
    widget.onMoved(
      _kept(
        sizing
            ? Rect.fromLTWH(
                from.left,
                from.top,
                math.max(widget.least.width, from.width + pulled.dx),
                math.max(widget.least.height, from.height + pulled.dy),
              )
            : from.shift(pulled),
      ),
    );
  }

  Map<Type, GestureRecognizerFactory> _pulls({required bool sizing}) => {
    PanGestureRecognizer:
        GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
          () => PanGestureRecognizer(
            supportedDevices: {...PointerDeviceKind.values},
          ),
          (pan) => pan
            ..onStart = ((_) => _start(sizing: sizing))
            ..onUpdate = _pull,
        ),
  };

  @override
  Widget build(BuildContext context) {
    final at = this.at, front = widget.front;
    final media = MediaQuery.of(context);
    final closesAtEnd =
        context.desk.titleBar.controls == RetroDesktopTitleControls.buttons;
    Widget window = _Frame(
      active: front,
      onClose: widget.onClose,
      child: widget.child,
    );
    if (widget.small) {
      window = MediaQuery(
        data: media.copyWith(size: at.size),
        child: window,
      );
    }
    return PositionedDirectional(
      start: at.left,
      top: at.top,
      width: at.width,
      height: at.height,
      child: Stack(
        children: [
          Positioned.fill(
            // The window in front is the one Tab and a screen reader are in:
            // the list and the menu bar name the others.
            child: ExcludeFocus(
              excluding: !front,
              child: ExcludeSemantics(
                excluding: !front,
                child: IgnorePointer(
                  ignoring: !front,
                  // What a page's own navigator hides from a screen reader ends
                  // at its window.
                  child: Semantics(container: true, child: window),
                ),
              ),
            ),
          ),
          if (!front)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: widget.onFront,
              ),
            ),
          // The title, but for the close key at its start or its end.
          PositionedDirectional(
            start: closesAtEnd ? 0 : 40,
            end: closesAtEnd ? 40 : 0,
            top: 0,
            height: 28,
            child: RawGestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              gestures: _pulls(sizing: false),
            ),
          ),
          PositionedDirectional(
            end: 0,
            bottom: 0,
            width: 16,
            height: 16,
            child: MouseRegion(
              cursor: Directionality.of(context) == TextDirection.rtl
                  ? SystemMouseCursors.resizeUpRightDownLeft
                  : SystemMouseCursors.resizeUpLeftDownRight,
              child: RawGestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                gestures: _pulls(sizing: true),
                child: CustomPaint(
                  painter: _Grip(
                    context.desk.colors,
                    rtl: Directionality.of(context) == TextDirection.rtl,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The corner a window is sized by: three ridges.
class _Grip extends CustomPainter {
  const _Grip(this.colors, {required this.rtl});

  final RetroDesktopColors colors;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) canvas.scale(-1, 1);
    if (rtl) canvas.translate(-size.width, 0);
    for (final reach in const [4.0, 7.0, 10.0]) {
      for (final (color, by) in [
        (colors.bevelLight, 0.0),
        (colors.bevelDarker, 1.0),
      ]) {
        for (var i = 0.0; i < reach; i++) {
          canvas.drawRect(
            Rect.fromLTWH(12 - reach + i + by, 12 - i, 1, 1),
            Paint()..color = color,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Grip old) => old.colors != colors || old.rtl != rtl;
}
