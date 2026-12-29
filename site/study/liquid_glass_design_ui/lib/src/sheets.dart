part of '../stint_liquid_glass_design.dart';

/// Where a form on a sheet hands over its two ways out.
class _SheetBar extends InheritedWidget {
  const _SheetBar({required this.ways, required super.child});

  final ValueNotifier<_Ways?> ways;

  static ValueNotifier<_Ways?>? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_SheetBar>()?.ways;

  @override
  bool updateShouldNotify(_SheetBar old) => ways != old.ways;
}

/// Raises a sheet of glass under [title] with what [builder] makes, and hears what it was closed with.
Future<T?> _raise<T>(BuildContext context, {required String title, required List<Widget> Function(BuildContext context) builder}) =>
    Navigator.of(context, rootNavigator: true).push(_SheetRoute<T>(title: title, builder: builder));

class _SheetRoute<T> extends PopupRoute<T> {
  _SheetRoute({required this.title, required this.builder, this.leave});

  final String title;
  final List<Widget> Function(BuildContext context) builder;

  /// Asked in place of closing, where something could be lost.
  final VoidCallback? leave;

  @override
  Color? get barrierColor => null;
  @override
  bool get barrierDismissible => false;
  @override
  String? get barrierLabel => null;
  @override
  Duration get transitionDuration => const Duration(milliseconds: 500);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, _) => _Sheet(animation: animation, title: title, leave: leave, builder: builder);
}

/// A sheet while its route is there: it comes up as that comes and goes down as it goes.
class _Sheet extends StatefulWidget {
  const _Sheet({required this.animation, required this.title, this.leave, required this.builder});

  final Animation<double> animation;
  final String title;
  final VoidCallback? leave;
  final List<Widget> Function(BuildContext context) builder;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  final _ways = ValueNotifier<_Ways?>(null);
  bool _begun = false;

  /// How high what lies on it is: a window with the room for that shows it whole.
  double _high = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _begun = true);
    });
  }

  @override
  void dispose() {
    _ways.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.animation,
    builder: (context, _) => GlassSheet(
      open: _begun && widget.animation.status.isForwardOrCompleted,
      onOpenChanged: (open) {
        // Not once more while it goes already: that would close the page under it. And at once, without asking: the sheet itself holds back a
        // question, and would ask again.
        if (!open && widget.animation.status.isForwardOrCompleted) widget.leave != null ? widget.leave!() : Navigator.pop(context);
      },
      card: GlassSizes.isDesktopOf(context) ? Size(440, math.max(640, _high)) : Size(580, math.max(660, _high)),
      grouped: true,
      semanticLabel: widget.title,
      content: (context) => _SheetBar(
        ways: _ways,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _bar(context),
            Flexible(
              child: SingleChildScrollView(
                child: _Measured(
                  onSize: (size) {
                    if (!mounted) return;
                    final high = _gap(context) + _barHigh(context) + size.height;
                    if (high != _high) setState(() => _high = high);
                  },
                  child: Padding(
                    padding: _sides(context).copyWith(bottom: math.max(MediaQuery.paddingOf(context).bottom, 12)),
                    child: Builder(builder: _parts),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      child: const SizedBox.expand(),
    ),
  );

  Widget _parts(BuildContext context) {
    final parts = widget.builder(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: parts.every((part) => part is _Row) ? [GlassListSection(margin: EdgeInsets.zero, children: parts)] : parts,
    );
  }

  /// The room round its bar, and how high that is.
  double _gap(BuildContext context) => GlassSizes.isDesktopOf(context) ? 12 : 16;
  double _barHigh(BuildContext context) => GlassSizes.isDesktopOf(context) ? 36 : 44;

  /// The cross at its start, the title in its middle, and the tinted check at its end where something is to be kept.
  Widget _bar(BuildContext context) => ListenableBuilder(
    listenable: _ways,
    builder: (context, _) {
      final w = context.words, ways = _ways.value, desk = GlassSizes.isDesktopOf(context);
      final closes = ways != null && ways.other.$1 == w.cancel;
      return Padding(
        padding: EdgeInsets.all(_gap(context)).copyWith(bottom: 0),
        child: SizedBox(
          height: _barHigh(context),
          child: NavigationToolbar(
            leading: GlassButtonGroup(
              items: [
                GlassBarItem(
                  icon: const Icon(CupertinoIcons.xmark),
                  semanticLabel: ways == null ? w.close : w.cancel,
                  onPressed: closes ? ways.other.$2 : () => Navigator.pop(context),
                ),
              ],
            ),
            middle: Semantics(
              header: true,
              child: Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: desk ? 15 : 17, fontWeight: FontWeight.w600),
              ),
            ),
            trailing: ways == null
                ? null
                : GlassButtonGroup(
                    tint: _Ink.accent(context),
                    items: [GlassBarItem(icon: const Icon(CupertinoIcons.checkmark), semanticLabel: ways.main.$1, onPressed: ways.ready ? ways.main.$2 : null)],
                  ),
          ),
        ),
      );
    },
  );
}

/// A new task on its sheet: the sheet's cross and its tick are the ways out, and the tick wakes up with a title.
class _NewTask extends StatelessWidget {
  const _NewTask({required this.back, required this.create, required this.body});

  final VoidCallback? back;

  /// The button a page has for it at its foot.
  final Widget? create;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final host = context.workspace, w = context.words, create = this.create, draft = host.c.draft;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Ways(
          other: (w.cancel, back ?? host.leaveNew),
          main: (w.createTask, create is _Button ? create.onPressed ?? () {} : () {}),
          ready: draft != null && w.text(draft.task.title).trim().isNotEmpty,
        ),
        body,
      ],
    );
  }
}

/// Opens a menu of [choices] out of [anchor], for a button that isn't the menu's own.
Future<T?> _menuAt<T>(BuildContext anchor, {required String label, required List<StudioChoice<T>> choices}) {
  final overlay = Overlay.of(anchor, rootOverlay: true), box = anchor.findRenderObject()! as RenderBox;
  final at = box.localToGlobal(Offset.zero, ancestor: overlay.context.findRenderObject()) & box.size;
  final done = Completer<T?>(), back = FocusManager.instance.primaryFocus;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => Stack(
      children: [
        Positioned.fromRect(
          rect: at,
          child: _MenuAt(
            label: label,
            items: [
              for (final choice in choices)
                GlassMenuItem(
                  label: choice.label,
                  // The words say it.
                  icon: switch (choice.leading) {
                    final sign? => ExcludeSemantics(child: sign),
                    null => null,
                  },
                  checked: choice.chosen ? true : null,
                  destructive: choice.danger,
                  onSelected: () {
                    if (!done.isCompleted) done.complete(choice.value);
                  },
                ),
            ],
            onClosed: () {
              if (!done.isCompleted) done.complete(null);
              if (back?.context?.mounted ?? false) back!.requestFocus();
            },
            onGone: () => entry
              ..remove()
              ..dispose(),
          ),
        ),
      ],
    ),
  );
  overlay.insert(entry);
  return done.future;
}

class _MenuAt extends StatefulWidget {
  const _MenuAt({required this.label, required this.items, required this.onClosed, required this.onGone});

  final String label;
  final List<GlassMenuItem> items;

  /// Told as it sets off back into its button, and once it is there.
  final VoidCallback onClosed, onGone;

  @override
  State<_MenuAt> createState() => _MenuAtState();
}

class _MenuAtState extends State<_MenuAt> {
  final _menu = GlobalKey();
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _button?.onOpenChanged?.call(true);
      WidgetsBinding.instance.addPostFrameCallback(_watch);
    });
  }

  /// The menu's own button, which opens it.
  GlassUnfold? get _button {
    GlassUnfold? found;
    void look(Element element) {
      if (element.widget case final GlassUnfold button) {
        found = button;
      } else if (found == null) {
        element.visitChildren(look);
      }
    }

    _menu.currentContext?.visitChildElements(look);
    return found;
  }

  Future<void> _watch(Duration _) async {
    if (!mounted) return;
    final open = _button?.open ?? false;
    if (open) _opened = true;
    if (_opened && !open) {
      widget.onClosed();
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (mounted) widget.onGone();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback(_watch);
  }

  @override
  Widget build(BuildContext context) => GlassMenu(key: _menu, semanticLabel: widget.label, items: widget.items, child: const SizedBox.expand());
}

/// Asks one of [answers] on an alert.
Future<T?> _ask<T>(BuildContext context, {required String title, String? message, required List<(T?, String, StudioAct)> answers}) async {
  T? given;
  await showGlassAlert(
    context,
    title: title,
    message: message,
    actions: [
      for (final (value, label, act) in answers)
        GlassAlertAction(
          label: label,
          cancel: value == null,
          destructive: act == StudioAct.danger,
          preferred: act == StudioAct.main,
          onPressed: () => given = value,
        ),
    ],
  );
  return given;
}
