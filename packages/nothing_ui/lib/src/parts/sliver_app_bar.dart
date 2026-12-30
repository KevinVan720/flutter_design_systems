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

/// The bar at the top of a page that scrolls: the page's name stands large
/// under it, and shrinks into it as the page scrolls.
///
/// A name that is too long for one line is set smaller, over as many lines as
/// it needs; it scrolls away with the page and comes back in the bar. In a
/// window wider than a phone's a short name stands in the bar from the start.
///
/// ```dart
/// CustomScrollView(
///   slivers: [
///     const NothingSliverAppBar(title: 'Tasks'),
///     SliverList.list(children: tasks),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class NothingSliverAppBar extends StatelessWidget {
  /// A bar named [title].
  const NothingSliverAppBar({
    super.key,
    required this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.maxWidth = nothingPageWidth,
    this.style,
  });

  /// The page's name.
  final String title;

  /// What stands before it, in place of the button back.
  final Widget? leading;

  /// Buttons at its end.
  final List<Widget> actions;

  /// Whether a page that can be left gets a button back.
  final bool automaticallyImplyLeading;

  /// How far its name and its buttons stand apart at most: as wide as what the
  /// page holds, in the middle of the bar. [double.infinity] puts them at the
  /// bar's ends.
  final double maxWidth;

  /// Its look over [NothingThemeData.appBarStyle]: the face, the page's own
  /// unless it is given, the name's words and the padding at both sides.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).appBarStyle,
    ], const {});
    final back =
        leading ?? (automaticallyImplyLeading ? nothingBack(context) : null);
    final phone = MediaQuery.sizeOf(context).width < 600;
    final margin = nothingPageMargin(context);
    final own = part.padding(
      EdgeInsetsDirectional.only(
        start: margin + (phone && back == null ? 4 : 0),
        end: margin + (phone ? 4 : 0),
      ),
    );
    final scaler = MediaQuery.textScalerOf(context);
    final ink = part.ink(part.colors.ink);
    final compact = part.isCompact;
    // Beside a list of places the names of the pages stand on one line.
    final inBar = compact || !phone;
    final several = part.text(part.type.headline, ink);
    final backGap = nothingBackGap(context, compact ? 12 : 4);
    // A phone's page with a way back has a smaller name.
    final large = back == null || inBar
        ? part.text(part.type.display, ink)
        : several;
    double heightOf(TextStyle style, double width, {int? lines}) {
      final text = TextPainter(
        text: TextSpan(text: title, style: style),
        textDirection: part.direction,
        textScaler: scaler,
        maxLines: lines,
      )..layout(maxWidth: width);
      final fits = lines == null || !text.didExceedMaxLines;
      final height = text.height;
      text.dispose();
      return fits ? height : -1;
    }

    final bar = SliverLayoutBuilder(
      builder: (context, SliverConstraints constraints) {
        final side = math.max(
          0.0,
          (constraints.crossAxisExtent - own.horizontal - maxWidth) / 2,
        );
        final padding = own + EdgeInsets.symmetric(horizontal: side);
        final width = constraints.crossAxisExtent - padding.horizontal - 8;
        // In a wide window the bar's buttons stand on the same line.
        final room = inBar
            ? width -
                  (back == null ? 0 : part.height + backGap) -
                  actions.length * (part.height + 12)
            : width;
        final one = heightOf(large, math.max(room, 0), lines: 1);
        return SliverPersistentHeader(
          pinned: true,
          delegate: _LargeTitle(
            part: part,
            title: title,
            back: back,
            backGap: backGap,
            actions: actions,
            padding: padding,
            indent: !phone
                ? 0
                : back == null
                ? 4
                : 8,
            top: MediaQuery.paddingOf(context).top,
            large: one < 0 ? several : large,
            // The name's own height; null for a short one in a wide bar.
            below: one < 0
                ? heightOf(several, math.max(width, 0))
                : inBar
                ? null
                : one,
            wraps: one < 0,
            // Large text in a wide bar makes it higher.
            least: inBar ? math.max(72, one + 8) : 0,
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
      ..add(StringProperty('title', title))
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(
        DoubleProperty('maxWidth', maxWidth, defaultValue: nothingPageWidth),
      )
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

class _LargeTitle extends SliverPersistentHeaderDelegate {
  const _LargeTitle({
    required this.part,
    required this.title,
    required this.back,
    required this.backGap,
    required this.actions,
    required this.padding,
    required this.indent,
    required this.top,
    required this.large,
    required this.below,
    required this.wraps,
    required this.least,
  });

  final NothingPart part;
  final String title;
  final Widget? back;
  final double backGap;
  final List<Widget> actions;
  final EdgeInsets padding;

  // How far in the name stands from the buttons' edge.
  final double indent;
  final double top;
  final TextStyle large;
  final double? below;
  final bool wraps;
  final double least;

  double get _bar =>
      math.max(nothingBarHeight(part, back: back != null), least);

  // How far a phone's name stands under the middle of the bar.
  double get _down => (back == null ? 47.5 : 42) + _tall;

  // Half of what a name in large text is higher than one in the usual size.
  double get _tall => switch (below) {
    null => 0,
    final height => (height - (back == null ? 41 : 35)) / 2,
  };

  // How much the name takes under the bar.
  double get _extra => switch (below) {
    null => 10,
    // The content begins 53.5 under the middle of the name, 56 where the page
    // has a way back.
    final height when wraps => height + 34,
    _ => _down + _tall + (back == null ? 53.5 : 56) - _bar / 2,
  };

  @override
  double get minExtent => top + _bar;

  @override
  double get maxExtent => top + _bar + _extra;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final page = part.look.backgroundColor ?? part.colors.page;
    final small = nothingBarTitle(part);
    final rtl = part.direction == TextDirection.rtl;
    final beside = back == null ? indent : part.height + backGap;
    final bar = Stack(
      fit: StackFit.expand,
      children: [
        if (wraps)
          PositionedDirectional(
            start: 0,
            end: 0,
            top: top + _bar - 3 - shrinkOffset,
            child: Padding(
              padding: padding + EdgeInsets.symmetric(horizontal: indent),
              child: Semantics(
                container: true,
                sortKey: const OrdinalSortKey(1),
                header: true,
                child: Text(title, style: large),
              ),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: top + _bar,
          // What scrolls under the bar goes out at its foot.
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [page, page, page.withValues(alpha: 0)],
                stops: const [0, 0.78, 1],
              ),
            ),
          ),
        ),
        Positioned(
          left: padding.left,
          right: padding.right,
          top: top,
          height: _bar,
          child: Row(
            children: [
              if (back case final back?)
                Semantics(
                  container: true,
                  explicitChildNodes: true,
                  sortKey: const OrdinalSortKey(0),
                  child: back,
                ),
              const Spacer(),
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
        if (wraps)
          _inBar(
            ExcludeSemantics(
              child: Opacity(
                opacity: ((shrinkOffset - 26) / 26).clamp(0, 1),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: large.copyWith(
                    fontSize: small.fontSize,
                    letterSpacing: small.letterSpacing,
                    wordSpacing: small.wordSpacing,
                  ),
                ),
              ),
            ),
            start: beside,
            end: actions.length * (part.height + 8) + 8,
          )
        else
          _shrinking(shrinkOffset, beside, rtl: rtl),
      ],
    );
    // One thing to a screen reader, as wide as the page: it is read before
    // what the page holds. In a layer of its own: the page scrolls under it.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      textDirection: part.direction,
      child: RepaintBoundary(child: bar),
    );
  }

  Widget _inBar(Widget child, {double start = 0, double end = 0}) =>
      PositionedDirectional(
        start: _start + start,
        end: _end + end,
        top: top,
        height: _bar,
        child: IgnorePointer(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: child,
          ),
        ),
      );

  double get _start =>
      part.direction == TextDirection.ltr ? padding.left : padding.right;
  double get _end =>
      part.direction == TextDirection.ltr ? padding.right : padding.left;

  // One line, which rises into the bar and shrinks on the way.
  Widget _shrinking(double offset, double beside, {required bool rtl}) {
    final inBar = below == null;
    final way = (offset / (inBar ? 40 : _extra - 4)).clamp(0.0, 1.0);
    final share = 1 - nothingBarTitle(part).fontSize! / large.fontSize!;
    final across = indent + (beside - indent) * (inBar ? 1 : way);
    final down = inBar ? 0.0 : _down * (1 - way);
    return PositionedDirectional(
      start: _start,
      end: _end,
      top: top,
      height: _bar,
      child: IgnorePointer(
        child: OverflowBox(
          alignment: AlignmentDirectional.centerStart,
          minHeight: 0,
          maxHeight: double.infinity,
          child: Transform.translate(
            offset: Offset(rtl ? -across : across, down),
            child: Transform.scale(
              scale: 1 - share * way,
              alignment: rtl ? Alignment.centerRight : Alignment.centerLeft,
              child: Semantics(
                container: true,
                sortKey: const OrdinalSortKey(1),
                header: true,
                child: Text(
                  title,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  style: large,
                ),
              ),
            ),
          ),
        ),
      ),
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
  Widget build(BuildContext context) => NothingPinned(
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
