import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'app_bar.dart';
import 'common.dart';
import 'page.dart';
import 'page_order.dart';

/// The bar at the top of a page that scrolls, for a [CustomScrollView]. It
/// stays at the top.
///
/// Put a [WeSliverPage] below it.
///
/// ```dart
/// CustomScrollView(
///   slivers: [
///     const WeSliverAppBar(title: 'Tasks'),
///     SliverList.list(children: tasks),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class WeSliverAppBar extends StatelessWidget {
  /// A bar with [title].
  const WeSliverAppBar({
    super.key,
    required this.title,
    this.largeTitle = false,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.maxWidth = wePageWidth,
    this.style,
  });

  /// The title of the page.
  final String title;

  /// Whether the title is large below the bar. It moves into the bar when the
  /// page scrolls.
  final bool largeTitle;

  /// Something before the title, instead of the back button.
  final Widget? leading;

  /// Buttons at the end.
  final List<Widget> actions;

  /// Whether it has a back button when there is a page to go back to.
  final bool automaticallyImplyLeading;

  /// The greatest width of the content of the bar. Give the [WeSliverPage]
  /// below it the same.
  final double maxWidth;

  /// Its style, over [WeThemeData.appBarStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and `padding`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).appBarStyle,
    ], const {});
    final back =
        leading ?? (automaticallyImplyLeading ? weBack(context) : null);
    return _AnswersAtOnce(
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.crossAxisExtent;
          final margin = weIsPhone(context) ? weSide : 24.0;
          final side = maxWidth < wide - 2 * margin
              ? (wide - maxWidth) / 2
              : margin;
          final large = largeTitle
              ? part.text(part.type.headline, part.ink(part.colors.ink))
              : null;
          var below = 0.0;
          if (large != null) {
            final words = TextPainter(
              text: TextSpan(text: title, style: large),
              textDirection: part.direction,
              textScaler: MediaQuery.textScalerOf(context),
            )..layout(maxWidth: wide - 2 * side);
            below = words.height + 24;
            words.dispose();
          }
          return SliverPersistentHeader(
            pinned: true,
            delegate: _Bar(
              part: part,
              title: title,
              back: back,
              actions: actions,
              side: side,
              top: MediaQuery.paddingOf(context).top,
              height: weBarHeight(context),
              large: large,
              below: below,
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: wePageWidth))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

class _Bar extends SliverPersistentHeaderDelegate {
  const _Bar({
    required this.part,
    required this.title,
    required this.back,
    required this.actions,
    required this.side,
    required this.top,
    required this.height,
    required this.large,
    required this.below,
  });

  final WePart part;
  final String title;
  final Widget? back;
  final List<Widget> actions;

  // The room at both sides of the page.
  final double side;
  final double top;
  final double height;

  // The large name's words, and the room it takes under the bar.
  final TextStyle? large;
  final double below;

  @override
  double get minExtent => top + height;

  @override
  double get maxExtent => top + height + below;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final words = large;
    // The name is in the bar once the large one has gone.
    final gone = words == null || shrinkOffset > below - 16;
    Widget name = AnimatedOpacity(
      opacity: gone ? 1 : 0,
      duration: weQuick,
      child: Text(title),
    );
    if (words != null) name = ExcludeSemantics(child: name);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      textDirection: part.direction,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (words != null)
            Positioned(
              left: side,
              right: side,
              bottom: 16,
              child: Semantics(
                container: true,
                header: true,
                sortKey: const OrdinalSortKey(1),
                child: Text(title, style: words),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: top + height,
            child: ColoredBox(
              color: part.look.backgroundColor ?? part.colors.page,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  side - weSide,
                  top,
                  side - weSide,
                  0,
                ),
                child: weBarRow(
                  context,
                  part,
                  leading: back,
                  title: name,
                  actions: actions,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_Bar old) => true;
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
  Widget build(BuildContext context) => WePinned(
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
