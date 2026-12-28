import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Whether [anchor] stands in the end half of the window, where a menu ends with
/// its button. In the start half, as in a bar at the side, it begins with it.
bool standsAtEnd(BuildContext anchor) {
  final navigator = Navigator.of(anchor, rootNavigator: true);
  final box = anchor.findRenderObject()! as RenderBox;
  final window = navigator.context.findRenderObject()! as RenderBox;
  final middle = box.localToGlobal(
    box.size.center(Offset.zero),
    ancestor: window,
  );
  final atRight = middle.dx > window.size.width / 2;
  return switch (Directionality.of(anchor)) {
    TextDirection.ltr => atRight,
    TextDirection.rtl => !atRight,
  };
}

/// Opens a menu at [anchor], in a look whose menu opens from a button of its
/// own. [menu] builds it round an anchor that lies unseen over [anchor] and
/// opens by itself. The future ends when the menu has closed.
Future<void> openAt(
  BuildContext anchor, {
  required String label,
  required Widget Function(
    BuildContext context,
    RawOverlayAnchorBuilder builder,
  )
  menu,
}) {
  final navigator = Navigator.of(anchor, rootNavigator: true);
  final box = anchor.findRenderObject()! as RenderBox;
  final window = navigator.context.findRenderObject();
  return navigator.push(
    _AnchoredRoute(
      box.localToGlobal(Offset.zero, ancestor: window) & box.size,
      label: label,
      menu: menu,
    ),
  );
}

/// Whether [anchor] stands in the second half of the window. What opens from it
/// then ends where it does, so that it stays over the page.
bool standsAtEnd(BuildContext anchor) {
  final box = anchor.findRenderObject()! as RenderBox;
  final middle = box.localToGlobal(box.size.center(Offset.zero)).dx;
  return (middle > MediaQuery.sizeOf(anchor).width / 2) ==
      (Directionality.of(anchor) == TextDirection.ltr);
}

class _AnchoredRoute extends PopupRoute<void> {
  _AnchoredRoute(this.at, {required this.label, required this.menu});

  final Rect at;
  final String label;
  final Widget Function(BuildContext context, RawOverlayAnchorBuilder builder)
  menu;

  @override
  Color? get barrierColor => null;
  @override
  bool get barrierDismissible => true;
  @override
  String get barrierLabel => label;
  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Widget buildPage(BuildContext context, _, _) => Stack(
    children: [Positioned.fromRect(rect: at, child: _OpensAtOnce(menu))],
  );
}

class _OpensAtOnce extends StatefulWidget {
  const _OpensAtOnce(this.menu);

  final Widget Function(BuildContext context, RawOverlayAnchorBuilder builder)
  menu;

  @override
  State<_OpensAtOnce> createState() => _OpensAtOnceState();
}

class _OpensAtOnceState extends State<_OpensAtOnce> {
  bool asked = false, opened = false;

  Widget _anchor(BuildContext context, RawOverlayAnchor anchor) {
    if (anchor.isOpen) {
      opened = true;
    } else if (opened) {
      _afterFrame(() {
        final route = ModalRoute.of(this.context)!;
        if (route.isActive) Navigator.of(this.context).removeRoute(route);
      });
    } else if (!asked) {
      asked = true;
      _afterFrame(anchor.open);
    }
    return const SizedBox.expand();
  }

  void _afterFrame(VoidCallback act) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) act();
      });

  @override
  Widget build(BuildContext context) => widget.menu(context, _anchor);
}
