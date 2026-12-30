import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'app_bar.dart';
import 'common.dart';
import 'page.dart';
import 'page_order.dart';

/// The bar at the top of a page, with a large title that gets small when the
/// page scrolls.
///
/// Use it as the first sliver of a [CustomScrollView].
///
/// ```dart
/// CustomScrollView(
///   slivers: [
///     const SpectrumSliverAppBar(title: 'Projects'),
///     SpectrumSliverPage(sliver: projects),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class SpectrumSliverAppBar extends StatelessWidget {
  /// A bar with [title].
  const SpectrumSliverAppBar({
    super.key,
    required this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.maxWidth = spectrumPageWidth,
    this.style,
  });

  /// The title of the page.
  final String title;

  /// Something before the title, instead of the back button.
  final Widget? leading;

  /// Buttons at the end.
  final List<Widget> actions;

  /// Whether it has a back button when there is a page to go back to.
  final bool automaticallyImplyLeading;

  /// The greatest width of its content, which should be that of the page.
  /// [double.infinity] uses the whole bar.
  final double maxWidth;

  /// Its style, over [SpectrumThemeData.appBarStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and `padding`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      style,
      SpectrumTheme.of(context).appBarStyle,
    ], const {});
    final back =
        leading ?? (automaticallyImplyLeading ? spectrumBack(context) : null);
    final margin = spectrumPageMargin(context);
    final own = part.padding(EdgeInsets.symmetric(horizontal: margin));
    final wide = MediaQuery.sizeOf(context).width >= 600;
    final large = part.text(
      wide ? part.type.heading.xl : part.type.heading.l,
      part.ink(part.colors.heading),
    );
    final bar = SliverLayoutBuilder(
      builder: (context, constraints) {
        final side = math.max(
          0.0,
          (constraints.crossAxisExtent - own.horizontal - maxWidth) / 2,
        );
        final padding = own + EdgeInsets.symmetric(horizontal: side);
        // Where the bar would hold nothing but the name, the large one takes
        // the bar's place; otherwise it stands under the buttons, or on their
        // line in a wide window.
        final beside = wide
            ? (back == null ? 0.0 : part.height) +
                  actions.length * (part.height + 8)
            : 0.0;
        final words =
            TextPainter(
              text: TextSpan(text: title, style: large),
              textDirection: part.direction,
              textScaler: MediaQuery.textScalerOf(context),
            )..layout(
              maxWidth: math.max(
                0,
                constraints.crossAxisExtent - padding.horizontal - beside,
              ),
            );
        final height = words.height;
        words.dispose();
        return SliverPersistentHeader(
          pinned: true,
          delegate: _LargeTitle(
            part: part,
            title: title,
            back: back,
            actions: actions,
            padding: padding,
            top: MediaQuery.paddingOf(context).top,
            large: large,
            height: height,
            isBeside: wide || back == null && actions.isEmpty,
          ),
        );
      },
    );
    return _AnswersAtOnce(sliver: bar);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title, defaultValue: null))
      ..add(IntProperty('actions', actions.length))
      ..add(
        FlagProperty(
          'automaticallyImplyLeading',
          value: automaticallyImplyLeading,
          ifTrue: 'automaticallyImplyLeading',
        ),
      )
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _LargeTitle extends SliverPersistentHeaderDelegate {
  const _LargeTitle({
    required this.part,
    required this.title,
    required this.back,
    required this.actions,
    required this.padding,
    required this.top,
    required this.large,
    required this.height,
    required this.isBeside,
  });

  final SpectrumPart part;
  final String title;
  final Widget? back;
  final List<Widget> actions;
  final EdgeInsets padding;
  final double top;
  final TextStyle large;
  // The large name's own height.
  final double height;
  // Whether it stands on the buttons' line, and not under them.
  final bool isBeside;

  static const double _bar = spectrumBarHeight;

  // How far under the page's top the large name begins, and what the page
  // scrolls until only the bar is left.
  double get _start => isBeside ? 24 : _bar + 4;
  double get _whole => _start + height + 16;

  @override
  double get minExtent => top + _bar;

  @override
  double get maxExtent => top + math.max(_bar, _whole);

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final c = part.colors;
    final page = part.look.backgroundColor ?? c.base;
    final way = maxExtent - minExtent;
    // The small name comes as the large one goes under the bar, and never
    // before the page scrolls: a large one alone lies nearly within the bar.
    final gone = math.max(12, _start + height - _bar);
    final small = ((shrinkOffset - gone + 12) / 12).clamp(0.0, 1.0);
    final under = shrinkOffset > way - 0.5 ? 1.0 : 0.0;
    final bar = Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: page),
        Positioned(
          left: padding.left,
          right: padding.right,
          top: top + _start - shrinkOffset,
          child: Semantics(
            container: true,
            sortKey: const OrdinalSortKey(1),
            header: true,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: isBeside && back != null ? part.height : 0,
                end: isBeside ? actions.length * (part.height + 8) : 0,
              ),
              child: Text(title, style: large),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: top + _bar,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: page.withValues(alpha: page.a * small),
                border: Border(
                  bottom: BorderSide(
                    color: c.gray[200].withValues(alpha: under),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: padding.left,
          right: padding.right,
          // Beside the large name they stand on its middle, and go up with it.
          top:
              top +
              (isBeside
                  ? math.max(0, _start + (height - _bar) / 2 - shrinkOffset)
                  : 0),
          height: _bar,
          child: Row(
            children: [
              if (back case final back?)
                Semantics(
                  container: true,
                  explicitChildNodes: true,
                  sortKey: const OrdinalSortKey(0),
                  child: Transform.translate(
                    offset: Offset(
                      part.direction == TextDirection.ltr ? -8 : 8,
                      0,
                    ),
                    child: back,
                  ),
                ),
              Expanded(
                child: ExcludeSemantics(
                  child: Opacity(
                    opacity: small,
                    child: Text(
                      title,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: part.text(part.type.title.l, part.ink(c.heading)),
                    ),
                  ),
                ),
              ),
              Semantics(
                container: true,
                explicitChildNodes: true,
                textDirection: part.direction,
                sortKey: const OrdinalSortKey(2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final action in actions) ...[
                      const SizedBox(width: 8),
                      action,
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
    // One thing to a screen reader, as wide as the page: it is read before
    // what the page holds.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      textDirection: part.direction,
      child: bar,
    );
  }

  @override
  bool shouldRebuild(_LargeTitle old) => true;
}

// A list that glides takes no touch but the one that stops it, and the bar over
// it lies in the same list. This lets the bar's buttons answer meanwhile; what
// is under the bar still only stops.
class _AnswersAtOnce extends StatefulWidget {
  const _AnswersAtOnce({required this.sliver});

  final Widget sliver;

  @override
  State<_AnswersAtOnce> createState() => _AnswersAtOnceState();
}

class _AnswersAtOnceState extends State<_AnswersAtOnce> {
  ScrollPosition? _position;
  final ValueNotifier<bool> _glides = ValueNotifier(false);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position == _position) return;
    _position?.isScrollingNotifier.removeListener(_changed);
    _position = position?..isScrollingNotifier.addListener(_changed);
    _glides.value = false;
  }

  @override
  void dispose() {
    _position?.isScrollingNotifier.removeListener(_changed);
    _glides.dispose();
    super.dispose();
  }

  void _changed() {
    final position = _position!;
    // The list's own gate. It stays open for a trackpad, and then for the rows
    // too.
    final gate = context.findAncestorRenderObjectOfType<RenderIgnorePointer>();
    _glides.value =
        position.isScrollingNotifier.value && (gate?.ignoring ?? false);
    if (_glides.value) position.context.setIgnorePointer(false);
  }

  @override
  Widget build(BuildContext context) => SpectrumPinned(
    child: _Gate(glides: _glides, child: widget.sliver),
  );
}

class _Gate extends SingleChildRenderObjectWidget {
  const _Gate({required this.glides, super.child});

  final ValueListenable<bool> glides;

  @override
  _RenderGate createRenderObject(BuildContext context) => _RenderGate(glides);

  @override
  void updateRenderObject(BuildContext context, _RenderGate gate) =>
      gate.glides = glides;
}

// Takes every touch in the list that its bar does not, while it glides.
class _RenderGate extends RenderProxySliver {
  _RenderGate(this.glides);

  ValueListenable<bool> glides;

  @override
  void performLayout() {
    super.performLayout();
    geometry = child!.geometry!.copyWith(
      hitTestExtent: constraints.viewportMainAxisExtent,
    );
  }

  @override
  bool hitTestSelf({
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) => glides.value;
}
