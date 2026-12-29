import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import 'calendar.dart';
import 'opening.dart';
import 'page.dart' show weIsPhone;
import 'popover.dart';
import 'sheet.dart';

/// Builds the field of a [WeChooser].
typedef WeChooserFieldBuilder = Widget Function(
  BuildContext context, {
  required bool isOpen,
  required VoidCallback open,
});

/// What a field gives to choose from: beside the field in a popover, and in a
/// sheet under a finger on a phone. Not exported.
class WeChooser extends StatefulWidget {
  /// The field of [fieldBuilder], which opens what [builder] builds.
  const WeChooser({
    super.key,
    required this.title,
    this.semanticLabel,
    required this.fieldBuilder,
    required this.builder,
    this.spreads = false,
  });

  /// The sheet's heading.
  final String title;

  /// The popover's name for a screen reader; [title] when null.
  final String? semanticLabel;

  /// The field.
  final WeChooserFieldBuilder fieldBuilder;

  /// What there is to choose from. It closes what it stands on with its second
  /// argument.
  final Widget Function(BuildContext context, VoidCallback close) builder;

  /// Whether it is as wide as its field, on a phone and under a field about as
  /// wide as a month is, or as its sheet.
  final bool spreads;

  @override
  State<WeChooser> createState() => _WeChooserState();
}

class _WeChooserState extends State<WeChooser> {
  bool _sheet = false;

  // A calendar keeps its own width and height; where it has no room under its
  // field it opens over it.
  static const _placement = RawPopoverPlacement(
    gap: 8,
    align: RawPopoverAlign.start,
    fit: RawPopoverFit.whole,
    matchAnchorWidth: false,
  );

  static bool _onPhone(BuildContext context) {
    final window = MediaQuery.sizeOf(context);
    return weInSheet(context) && window.height > window.width;
  }

  Future<void> _showSheet() async {
    setState(() => _sheet = true);
    final name = widget.semanticLabel ?? widget.title;
    await showWeBottomSheet<void>(
      context: context,
      title: Text(widget.title),
      semanticLabel: name,
      builder: (context) {
        final child = widget.builder(context, Navigator.of(context).pop);
        return widget.spreads
            ? WeSpread(child: child)
            : Center(heightFactor: 1, child: child);
      },
    );
    if (mounted) setState(() => _sheet = false);
  }

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: weOpeningMotion,
    semanticLabel: widget.semanticLabel ?? widget.title,
    placement: _placement,
    anchorBuilder: (context, anchor) => widget.fieldBuilder(
      context,
      isOpen: _sheet || anchor.isOpen,
      open: _onPhone(context) ? _showSheet : anchor.toggle,
    ),
    overlayBuilder: (context, info) {
      final field = info.anchorRect.width;
      // Under a field from edge to edge it keeps off the edges.
      final wide = math.min(field, info.maxSize.width);
      final spread =
          widget.spreads &&
          (weIsPhone(context) || field <= _most) &&
          wide >= _least(context);
      final child = widget.builder(context, info.close);
      return ConstrainedBox(
        constraints: BoxConstraints.loose(info.maxSize)
            .tighten(width: spread ? wide : null),
        child: WeFloating(
          animation: info.animation,
          style: const WeStyle(
            padding: WidgetStatePropertyAll(EdgeInsets.zero),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: spread ? WeSpread(child: child) : child,
          ),
        ),
      );
    },
  );

  // Under a wider field the days of a month fall apart.
  static const double _most = 420;

  // Seven days and the room at their sides: under a field that is narrower the
  // calendar keeps its own width.
  double _least(BuildContext context) => 7 * WeMonths.dayOf(context) + 32;
}
