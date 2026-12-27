import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/shape.dart';
import '../theme/static_color.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_button.dart';
import 'action_group.dart';
import 'common.dart';

/// What can be done with the rows that are chosen: a bar that comes up over the
/// foot of a table or a list, says how many there are and has buttons for them.
///
/// It shows while [count] is not 0. Escape, and the cross at its start, let the
/// rows go. What scrolls under it gets room at its end through the page's
/// padding.
///
/// ```dart
/// SpectrumActionBar(
///   count: chosen.length,
///   onClear: clear,
///   label: (count) => '${count} chosen',
///   actions: [
///     SpectrumActionButton(
///       quiet: true,
///       onPressed: move,
///       child: const Text('Move'),
///     ),
///   ],
///   child: table,
/// )
/// ```
///
/// {@category Actions}
class SpectrumActionBar extends StatefulWidget {
  /// A bar over the foot of [child].
  const SpectrumActionBar({
    super.key,
    required this.count,
    required this.label,
    required this.onClear,
    this.actions = const [],
    this.emphasized = false,
    this.clearLabel,
    this.style,
    required this.child,
  });

  /// How many rows are chosen; the bar is gone at 0.
  final int count;

  /// Says how many there are.
  final String Function(int count) label;

  /// Lets the rows go.
  final VoidCallback onClear;

  /// Quiet buttons at its end; a `SpectrumActionButton` each.
  final List<Widget> actions;

  /// Whether it is dark on a light page, and light on a dark one: for a bar
  /// that should not be missed.
  final bool emphasized;

  /// What a screen reader calls the cross; the localized "Close" when null.
  final String? clearLabel;

  /// Its look over [SpectrumThemeData.actionBarStyle]: the ground, the words,
  /// the corner and the padding.
  final SpectrumStyle? style;

  /// The table or the list it lies over.
  final Widget child;

  @override
  State<SpectrumActionBar> createState() => _SpectrumActionBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('count', count, defaultValue: null))
      ..add(IntProperty('actions', actions.length))
      ..add(FlagProperty('emphasized', value: emphasized, ifTrue: 'emphasized'))
      ..add(StringProperty('clearLabel', clearLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _SpectrumActionBarState extends State<SpectrumActionBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shown = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
    value: widget.count > 0 ? 1 : 0,
  );

  // On its way out it says what it said last.
  late int _count = widget.count;

  @override
  void didUpdateWidget(SpectrumActionBar old) {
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
    final part = SpectrumPart(context, [
      widget.style,
      SpectrumTheme.of(context).actionBarStyle,
    ], const {});
    final media = MediaQuery.of(context);
    final isOpen = widget.count > 0;
    final height = part.height + 24;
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
                          1 - spectrumEase.transform(_shown.value),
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

  Widget _bar(BuildContext context, SpectrumPart part) {
    final c = part.colors;
    final own = widget.emphasized
        ? (c.isDark ? SpectrumStaticColor.black : SpectrumStaticColor.white)
        : null;
    return Semantics(
      container: true,
      liveRegion: true,
      explicitChildNodes: true,
      child: part.surface(
        SpectrumFace(
          fill: widget.emphasized ? c.body : c.layer2,
          line: widget.emphasized || !c.isDark ? null : c.gray[200],
          radius: part.corners.card,
          elevation: SpectrumElevation.elevated,
        ),
        child: Padding(
          padding: part.padding(
            const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          ),
          child: Row(
            children: [
              SpectrumCloseButton(
                semanticLabel: widget.clearLabel,
                staticColor: own,
                onPressed: widget.onClear,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  widget.label(_count),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: part.text(
                    part.words,
                    part.ink(widget.emphasized ? c.gray[25] : c.body),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              SpectrumActionButtonGroup(
                quiet: true,
                staticColor: own,
                children: widget.actions,
              ),
            ],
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
