import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import 'calendar.dart' show HyperDayWidth;
import 'popover.dart';
import 'select.dart' show hyperOpeningMotion;
import 'sheet.dart';

/// Builds the field of a [HyperChooser].
typedef HyperChooserFieldBuilder = Widget Function(
  BuildContext context, {
  required bool isOpen,
  required VoidCallback open,
});

// The widest a panel stands: on a phone it ends where its field does, if a
// month has room there.
double _widest(RawPopoverInfo info) {
  final field = info.anchorRect.width;
  return info.maxSize.width < 464 && field >= 304 && field < info.maxSize.width
      ? field
      : info.maxSize.width;
}

/// What a field gives to choose from: beside the field in a popover, and in a
/// sheet under a finger on a phone. Not exported.
class HyperChooser extends StatefulWidget {
  /// The field of [fieldBuilder], which opens what [builder] builds.
  const HyperChooser({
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
  final HyperChooserFieldBuilder fieldBuilder;

  /// What there is to choose from. It closes what it stands on with its second
  /// argument.
  final Widget Function(BuildContext context, VoidCallback close) builder;

  /// Whether it is one month, or the wheels of a time, which can be as wide as
  /// its field in any window.
  final bool spreads;

  @override
  State<HyperChooser> createState() => _HyperChooserState();
}

class _HyperChooserState extends State<HyperChooser> {
  static const double _pad = 14;

  // What a day under a pointer can be so that the month ends where its field
  // does: narrower the figures crowd, wider the weeks fall apart.
  static const double _leastDay = 40, _mostDay = 54;

  bool _sheet = false;

  // A calendar keeps its own height; where it has no room under its field it
  // opens over it.
  static const _placement = RawPopoverPlacement(
    gap: 8,
    align: RawPopoverAlign.start,
    fit: RawPopoverFit.whole,
    matchAnchorWidth: false,
  );

  static bool _onPhone(BuildContext context) {
    final window = MediaQuery.sizeOf(context);
    return RawTapTargets.of(context).inputOn() == RawInput.touch &&
        window.width < 600 &&
        window.height > window.width;
  }

  Future<void> _showSheet() async {
    setState(() => _sheet = true);
    await showHyperBottomSheet<void>(
      context: context,
      title: Text(widget.title),
      semanticLabel: widget.semanticLabel ?? widget.title,
      builder: (context) => Center(
        heightFactor: 1,
        child: widget.builder(context, Navigator.of(context).pop),
      ),
    );
    if (mounted) setState(() => _sheet = false);
  }

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: hyperOpeningMotion,
    consumeOutsideTaps: true,
    semanticLabel: widget.semanticLabel ?? widget.title,
    placement: _placement,
    anchorBuilder: (context, anchor) => widget.fieldBuilder(
      context,
      isOpen: _sheet || anchor.isOpen,
      open: _onPhone(context) ? _showSheet : anchor.toggle,
    ),
    overlayBuilder: (context, info) {
      // A day where the calendar is as wide as its field.
      final day =
          (math.min(info.anchorRect.width, info.maxSize.width) - 2 * _pad) / 7;
      final narrow = MediaQuery.sizeOf(context).width < 600;
      // In a wider window it is that only near its own width.
      final fits =
          !narrow &&
          widget.spreads &&
          day >= _leastDay &&
          day <= _mostDay &&
          RawTapTargets.of(context).inputOn() != RawInput.touch;
      return ConstrainedBox(
        constraints: BoxConstraints.loose(
          Size(_widest(info), info.maxSize.height),
        ),
        child: HyperFloating(
          info: info,
          style: const HyperStyle(
            padding: WidgetStatePropertyAll(EdgeInsets.zero),
          ),
          child: HyperDayWidth(
            width: narrow || fits ? day : 0,
            exact: fits,
            // In a low window what is on it goes on to its edge.
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(_pad),
              child: widget.builder(context, info.close),
            ),
          ),
        ),
      );
    },
  );
}
