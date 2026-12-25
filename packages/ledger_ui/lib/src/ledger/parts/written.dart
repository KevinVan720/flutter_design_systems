import 'package:flutter/widgets.dart';

/// An entry changing in the book: the old one fades where it stands, the new
/// one is written over its place from where reading starts. Plumbing of the
/// swap and the rows.
Widget ledgerWritten(
  BuildContext context,
  Animation<double> presence,
  Widget child, {
  required bool isLeaving,
}) => isLeaving
    ? FadeTransition(opacity: presence, child: child)
    : ClipRect(
        clipper: _Written(
          presence,
          rtl: Directionality.of(context) == TextDirection.rtl,
        ),
        child: child,
      );

class _Written extends CustomClipper<Rect> {
  _Written(this.presence, {required this.rtl}) : super(reclip: presence);

  final Animation<double> presence;
  final bool rtl;

  // Room for what stands out of its box: a focus rule, an accent.
  static const double _room = 24;

  @override
  Rect getClip(Size size) {
    if (presence.value == 1) return (Offset.zero & size).inflate(_room);
    final written = size.width * presence.value;
    return rtl
        ? Rect.fromLTRB(
            size.width - written,
            -_room,
            size.width + _room,
            size.height + _room,
          )
        : Rect.fromLTRB(-_room, -_room, written, size.height + _room);
  }

  @override
  bool shouldReclip(_Written old) => old.presence != presence || old.rtl != rtl;
}
