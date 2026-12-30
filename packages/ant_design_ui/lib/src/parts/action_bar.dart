import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// A bar at the bottom of a table or a list with actions for its selected rows.
/// It says how many are selected and is hidden while [count] is 0.
///
/// Escape or the close button selects nothing. The list gets space at its end,
/// so that the bar hides no row, if it uses the padding of [MediaQuery].
///
/// ```dart
/// AntActionBar(
///   count: chosen.length,
///   onClear: clear,
///   label: (count) => '${count} chosen',
///   actions: [
///     AntButton(
///       type: AntButtonType.text,
///       onPressed: move,
///       child: const Text('Move'),
///     ),
///   ],
///   child: table,
/// )
/// ```
///
/// {@category Actions}
class AntActionBar extends StatefulWidget {
  /// A bar at the bottom of [child].
  const AntActionBar({
    super.key,
    required this.count,
    required this.label,
    required this.onClear,
    this.actions = const [],
    this.clearLabel,
    this.style,
    required this.child,
  });

  /// How many rows are selected; 0 hides the bar.
  final int count;

  /// Writes the text with the number.
  final String Function(int count) label;

  /// Called to select nothing.
  final VoidCallback onClear;

  /// Buttons at the end.
  final List<Widget> actions;

  /// The name of the close button for a screen reader; "Close" in the app's
  /// language when null.
  final String? clearLabel;

  /// Its style, over [AntThemeData.actionBarStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `minimumSize`.
  final AntStyle? style;

  /// The table or the list.
  final Widget child;

  @override
  State<AntActionBar> createState() => _AntActionBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('count', count))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _AntActionBarState extends State<AntActionBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shown = AnimationController(
    vsync: this,
    duration: antSlow,
    value: widget.count > 0 ? 1 : 0,
  );

  // On its way out it says what it said last.
  late int _count = widget.count;

  @override
  void didUpdateWidget(AntActionBar old) {
    super.didUpdateWidget(old);
    if (widget.count > 0) _count = widget.count;
    if ((widget.count > 0) == (old.count > 0)) return;
    if (rawReduceMotionOf(context)) {
      _shown.value = widget.count > 0 ? 1 : 0;
    } else if (widget.count > 0) {
      _shown.forward();
    } else {
      _shown.reverse();
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      widget.style,
      AntTheme.of(context).actionBarStyle,
    ], const {});
    final media = MediaQuery.of(context);
    final isOpen = widget.count > 0;
    final height = part.height + 2 * part.metrics.sm;
    return CallbackShortcuts(
      bindings: {
        if (isOpen)
          const SingleActivator(LogicalKeyboardKey.escape): widget.onClear,
      },
      child: Stack(
        children: [
          MediaQuery(
            data: isOpen
                ? media.copyWith(
                    padding: media.padding.copyWith(
                      bottom: media.padding.bottom + height + 8,
                    ),
                  )
                : media,
            child: widget.child,
          ),
          Positioned(
            left: 8,
            right: 8,
            bottom: 0,
            child: ClipRect(
              clipper: const _Above(),
              child: AnimatedBuilder(
                animation: _shown,
                builder: (context, child) => _shown.isDismissed
                    ? const SizedBox.shrink()
                    : FractionalTranslation(
                        translation: Offset(
                          0,
                          1 - antEaseInOut.transform(_shown.value),
                        ),
                        child: child,
                      ),
                child: IgnorePointer(
                  ignoring: !isOpen,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 8 + media.padding.bottom),
                    child: Align(
                      heightFactor: 1,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 960),
                        child: _bar(context, part),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar(BuildContext context, AntPart part) {
    final c = part.colors;
    return Semantics(
      container: true,
      liveRegion: true,
      explicitChildNodes: true,
      child: part.surface(
        AntFace(
          fill: c.elevated,
          line: antEdge(part),
          radius: part.corners.lg,
          shadows: AntElevation.floating.shadows(isDark: c.isDark),
        ),
        child: Padding(
          padding: part.padding(
            EdgeInsets.symmetric(
              horizontal: part.metrics.sm,
              vertical: part.metrics.sm,
            ),
          ),
          child: LayoutBuilder(
            builder: (context, box) => Row(
              spacing: part.metrics.xs,
              children: [
                AntButton.icon(
                  type: AntButtonType.text,
                  icon: const AntIcon(AntIcons.closeOutlined),
                  semanticLabel:
                      widget.clearLabel ??
                      RawWidgetsLocalizations.of(context).closeButtonLabel,
                  onPressed: widget.onClear,
                ),
                Expanded(
                  child: Text(
                    widget.label(_count),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: part.text(part.type.base, part.ink(c.text)),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth * 0.62),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: part.metrics.xs,
                      children: widget.actions,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// The bar's shadow is seen beside it and over it, and nothing under the foot.
class _Above extends CustomClipper<Rect> {
  const _Above();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-64, -64, size.width + 64, size.height);

  @override
  bool shouldReclip(_Above old) => false;
}
