/// @docImport 'page.dart';
library;

import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart' show SchedulerPhase;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/ground.dart';
import '../face/scene.dart';
import '../icons/icons.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'still.dart';

/// The width from which Hyper lays an app out for a tablet or a desktop: a
/// list of places at the side in place of a bar at the foot, and no large
/// titles.
///
/// {@category Navigation}
const double hyperWideWidth = 760;

/// How wide what a page holds is at most, unless the page asks for another
/// width: in a wider window it stands in the middle, and the bar's buttons at
/// its edges.
///
/// {@category Navigation}
const double hyperPageWidth = 1200;

/// The room between a page's sides and what it holds. Not exported.
double hyperPageMargin(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= hyperWideWidth ? 24 : 12;

/// The bar at the top of a page: a way back, the page's name in the middle and
/// its actions.
///
/// It stands still over a page that an app lays out by itself. For a page that
/// scrolls take a [HyperSliverAppBar], which has the large title.
///
/// ```dart
/// HyperAppBar(
///   title: const Text('Task details'),
///   actions: [
///     HyperIconButton.plain(
///       icon: const HyperIcon(HyperIcons.more),
///       semanticLabel: 'More',
///       onPressed: more,
///     ),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class HyperAppBar extends StatelessWidget {
  /// A bar with [title].
  const HyperAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.centerTitle = true,
    this.isOverPage = false,
    this.maxWidth = hyperPageWidth,
    this.style,
  });

  /// The page's name.
  final Widget? title;

  /// What stands before it, in place of the button back.
  final Widget? leading;

  /// Buttons at its end.
  final List<Widget> actions;

  /// Whether a page that can be left gets a button back.
  final bool automaticallyImplyLeading;

  /// Whether the title stands in the middle; at the start, and larger, when
  /// not, as over a list beside a page.
  final bool centerTitle;

  /// Whether the page has scrolled under it: its buttons get a face then.
  final bool isOverPage;

  /// How wide the page's content is at most: the bar's buttons stand at its
  /// edges.
  final double maxWidth;

  /// Its look over [HyperThemeData.appBarStyle]: the face, the title's words
  /// and the padding. Without a face of its own the page fades out under it.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) =>
      _Bar(bar: this, titleShows: true, face: isOverPage ? 1 : 0);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: hyperPageWidth))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.bar, required this.titleShows, required this.face});

  final HyperAppBar bar;
  final bool titleShows;
  final double face;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      bar.style,
      HyperTheme.of(context).appBarStyle,
    ], const {});
    final type = part.theme.textTheme;
    final wide = MediaQuery.sizeOf(context).width >= hyperWideWidth;
    final style = bar.centerTitle ? type.title : type.headline;
    final line =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    final back =
        bar.leading ??
        (bar.automaticallyImplyLeading &&
                (ModalRoute.canPopOf(context) ?? false)
            ? HyperIconButton.plain(
                icon: const HyperIcon(HyperIcons.back, weight: 2),
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .backButtonTooltip,
                onPressed: () => Navigator.maybePop(context),
              )
            : null);
    final name = bar.title;
    final moves = RawMotionScope.of(context) == RawMotionMode.full;
    return HyperBarScope(
      isOver: face > 0,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (part.look.backgroundColor case final own?)
            Positioned.fill(child: ColoredBox(color: own))
          else
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              bottom: -HyperBarVeil.past,
              child: IgnorePointer(
                child: HyperSprung(
                  value: face,
                  motion: HyperMotion.pressOut,
                  effects: true,
                  builder: (context, t, _) =>
                      HyperBarVeil(part: part, shown: t.clamp(0.0, 1.0)),
                ),
              ),
            ),
          SafeArea(
            bottom: false,
            child: _column(
              context,
              bar.maxWidth,
              Padding(
                padding: part.padding(
                  wide
                      ? EdgeInsetsDirectional.fromSTEB(
                          back == null && !bar.centerTitle ? 24 : 18,
                          14,
                          bar.centerTitle ? 18 : 12,
                          14,
                        )
                      : EdgeInsetsDirectional.fromSTEB(
                          back == null && !bar.centerTitle ? 28 : 12,
                          6,
                          12,
                          6,
                        ),
                ),
                child: SizedBox(
                  height: math.max(44, line),
                  child: NavigationToolbar(
                    middleSpacing: 8,
                    centerMiddle: bar.centerTitle,
                    leading: back == null
                        ? null
                        : Center(widthFactor: 1, child: back),
                    middle: name == null
                        ? null
                        : ExcludeSemantics(
                            excluding: !titleShows,
                            child: HyperSprung(
                              value: titleShows ? 1 : 0,
                              motion: titleShows
                                  ? HyperMotion.titleIn
                                  : HyperMotion.titleOut,
                              effects: true,
                              builder: (context, t, child) => Opacity(
                                opacity: t.clamp(0.0, 1.0),
                                child: Transform.translate(
                                  offset: Offset(0, moves ? 6 * (1 - t) : 0),
                                  child: child,
                                ),
                              ),
                              child: Semantics(
                                header: true,
                                child: hyperWords(
                                  name,
                                  style: part.text(
                                    style,
                                    part.ink(part.colors.ink),
                                  ),
                                  maxLines: 1,
                                ),
                              ),
                            ),
                          ),
                    trailing: bar.actions.isEmpty
                        ? null
                        : Padding(
                            // An icon stands in the room of its button; a
                            // button with words ends where the page does.
                            padding: EdgeInsetsDirectional.only(
                              end: wide && bar.actions.last is HyperButton
                                  ? (bar.centerTitle ? 6 : 12)
                                  : 0,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 6,
                              children: [
                                for (final action in bar.actions)
                                  action is HyperButton
                                      ? Flexible(child: action)
                                      : action,
                              ],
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
}

/// What a page that has scrolled goes under at its bar: it gets fainter step by
/// step, up to a little past the bar, and no edge is seen. Not exported.
class HyperBarVeil extends StatelessWidget {
  /// The veil of the bar that is [part], [shown] from 0 to 1.
  const HyperBarVeil({super.key, required this.part, required this.shown});

  /// The bar.
  final HyperPart part;

  /// How much of it is there.
  final double shown;

  /// How far it reaches past the bar's foot.
  static const double past = 40;

  @override
  Widget build(BuildContext context) {
    if (shown <= 0.002) return const SizedBox.expand();
    final c = part.colors;
    final onPicture = hyperHasGround(context);
    final (ground, share) = switch (part.ground) {
      _ when onPicture => (c.page, 0.4),
      HyperGroundKind.page || HyperGroundKind.glass => (c.page, 1.0),
      HyperGroundKind.card => (c.card, 1.0),
      HyperGroundKind.sheet => (c.sheet, 1.0),
    };
    Color at(double alpha) => ground.withValues(alpha: alpha * share * shown);
    final veil = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [at(1), at(0.985), at(0.74), at(0.35), at(0)],
          stops: const [0, 0.45, 0.64, 0.81, 1],
        ),
      ),
      child: const SizedBox.expand(),
    );
    final blur = part.feel.glass!.blur!;
    if (!onPicture || blur <= 0) return veil;
    // On a picture it is blurred away, a little at the bar's foot and wholly
    // behind the title, and goes some of the way back into the picture.
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final (sigma, none, all) in const [
          (3.0, 0.97, 0.74),
          (11.0, 0.8, 0.46),
        ])
          ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: sigma * blur,
                sigmaY: sigma * blur,
                tileMode: TileMode.mirror,
              ),
              child: CustomPaint(
                painter: _Melt(none, all, shown),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (box) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              for (final alpha in const [0.56, 0.5, 0.34, 0.14, 0.0])
                Color.fromRGBO(0, 0, 0, alpha * shown),
            ],
            stops: const [0, 0.45, 0.64, 0.81, 1],
          ).createShader(box),
          child: const HyperGroundSlice(),
        ),
      ],
    );
  }
}

// Inside a blurred layer: takes the blur out again towards the foot, so that
// it has no edge there. [none] and [all] are shares of the height; [shown] is
// how much of it is there over them.
class _Melt extends CustomPainter {
  const _Melt(this.none, this.all, this.shown);

  final double none, all, shown;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..blendMode = BlendMode.dstIn
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color.fromRGBO(0, 0, 0, shown), const Color(0x00000000)],
        stops: [all, none],
      ).createShader(Offset.zero & size),
  );

  @override
  bool shouldRepaint(_Melt old) =>
      none != old.none || all != old.all || shown != old.shown;
}

// [child] over a page's content of at most [width], in the middle.
Widget _column(BuildContext context, double width, Widget child) => Align(
  alignment: Alignment.topCenter,
  heightFactor: 1,
  child: ConstrainedBox(
    constraints: BoxConstraints(maxWidth: width + 2 * hyperPageMargin(context)),
    child: child,
  ),
);

/// The bar of a page that scrolls: its name stands large at the head of the
/// page, and gets small in the bar as the page goes up.
///
/// It is the first sliver of a [CustomScrollView]. In a wide window the name is
/// small from the start.
///
/// ```dart
/// CustomScrollView(
///   slivers: [
///     const HyperSliverAppBar(
///       title: Text('Today'),
///       largeTitle: Text('Good morning, Maya'),
///       subtitle: Text('Friday, November 20'),
///     ),
///     HyperSliverPage(sliver: SliverList.list(children: tasks)),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class HyperSliverAppBar extends StatefulWidget {
  /// A bar with [title], which is large at first.
  const HyperSliverAppBar({
    super.key,
    required this.title,
    this.largeTitle,
    this.subtitle,
    this.searchField,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.centerTitle = true,
    this.isLarge,
    this.maxWidth = hyperPageWidth,
    this.style,
  });

  /// The page's name.
  final Widget title;

  /// What stands large in its place at the head of the page; [title] when
  /// null.
  final Widget? largeTitle;

  /// A line under the large title.
  final Widget? subtitle;

  /// A field to search the page with, a `HyperSearchField`, under the large
  /// title. As the page goes up the field folds away first, and the title goes
  /// after it.
  final Widget? searchField;

  /// What stands before the title, in place of the button back.
  final Widget? leading;

  /// Buttons at its end.
  final List<Widget> actions;

  /// Whether a page that can be left gets a button back.
  final bool automaticallyImplyLeading;

  /// As [HyperAppBar.centerTitle].
  final bool centerTitle;

  /// Whether the name is large at first; when null, on a phone and not in a
  /// wide window.
  final bool? isLarge;

  /// As [HyperAppBar.maxWidth]; a [HyperSliverPage] under it is as wide.
  final double maxWidth;

  /// Its look over [HyperThemeData.appBarStyle]: the face, the title's words
  /// and the padding.
  final HyperStyle? style;

  @override
  State<HyperSliverAppBar> createState() => _HyperSliverAppBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(
        FlagProperty(
          'isLarge',
          value: isLarge,
          ifTrue: 'large',
          ifFalse: 'small',
        ),
      )
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: hyperPageWidth))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

class _HyperSliverAppBarState extends State<HyperSliverAppBar> {
  ScrollPosition? _page;
  final ValueNotifier<double> _gone = ValueNotifier(0);
  bool _over = false;
  bool _small = false;

  // How far a page has gone where the bar gets its ground, and where the
  // title stands in it, once the field is folded.
  static const double _groundFrom = 3, _titleAfter = 27;

  // How high the field to search with is.
  double _field = 0;

  double get _titleFrom => _field + _titleAfter;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final page = Scrollable.maybeOf(context)?.position;
    if (page == _page) return;
    _page?.removeListener(_scrolled);
    _page = page?..addListener(_scrolled);
    // A page may come in already scrolled.
    if (page != null && page.hasPixels) {
      _gone.value = page.pixels;
      _over = page.pixels > _groundFrom;
      _small = page.pixels > _titleFrom;
    }
  }

  @override
  void dispose() {
    _page?.removeListener(_scrolled);
    _gone.dispose();
    super.dispose();
  }

  void _scrolled() {
    final page = _page;
    if (page == null || !page.hasPixels) return;
    _gone.value = page.pixels;
    final over = page.pixels > _groundFrom, small = page.pixels > _titleFrom;
    if (over == _over && small == _small) return;
    void change() {
      if (!mounted) return;
      setState(() {
        _over = over;
        _small = small;
      });
    }

    // The page may be moved while it is laid out.
    if (WidgetsBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => change());
    } else {
      change();
    }
  }

  @override
  Widget build(BuildContext context) {
    final large =
        widget.isLarge ?? MediaQuery.sizeOf(context).width < hyperWideWidth;
    final bar = HyperAppBar(
      title: widget.title,
      leading: widget.leading,
      actions: widget.actions,
      automaticallyImplyLeading: widget.automaticallyImplyLeading,
      centerTitle: widget.centerTitle,
      maxWidth: widget.maxWidth,
      style: widget.style,
    );
    final field = widget.searchField;
    final sliver = _PinnedTitle(
      bar: _Bar(
        bar: bar,
        titleShows: !large || _small,
        // A large title goes in full ink, not under a veil.
        face: (large ? _small : _over) ? 1 : 0,
      ),
      large: large ? _large(context) : null,
      field: field == null
          ? null
          : _column(
              context,
              widget.maxWidth,
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: hyperPageMargin(context),
                ),
                child: _Folding(gone: _gone, child: field),
              ),
            ),
      onField: (height) => _field = height,
    );
    return HyperTabRun(child: sliver);
  }

  Widget _large(BuildContext context) {
    final type = HyperTheme.of(context).textTheme;
    final under = widget.subtitle;
    final ink = HyperPart(context, [
      widget.style,
      HyperTheme.of(context).appBarStyle,
    ], const {}).look.foregroundColor;
    return ValueListenableBuilder(
      valueListenable: _gone,
      builder: (context, gone, child) => Opacity(
        opacity: (1 - (gone - _field - 8) / 18).clamp(0.0, 1.0),
        child: child,
      ),
      child: SafeArea(
        top: false,
        bottom: false,
        child: _column(
          context,
          widget.maxWidth,
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 9, 28, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  // Large already: it grows by a tenth at most.
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.1,
                    child: DefaultTextStyle(
                      style: type.largeTitle.copyWith(color: ink),
                      child: widget.largeTitle ?? widget.title,
                    ),
                  ),
                ),
                if (under != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 1, bottom: 7),
                    child: DefaultTextStyle(
                      style: type.secondary,
                      child: under,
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

// A field under the large title, which gets lower from its foot as the page
// goes up; its words go first.
class _Folding extends StatefulWidget {
  const _Folding({required this.gone, required this.child});

  final ValueListenable<double> gone;
  final Widget child;

  @override
  State<_Folding> createState() => _FoldingState();
}

class _FoldingState extends State<_Folding> {
  late final Animation<double> _words = Animation.fromValueListenable(
    widget.gone,
    transformer: (gone) => (1 - (gone - 8) / 16).clamp(0.0, 1.0),
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: _Fold(
      gone: widget.gone,
      child: HyperFolding(words: _words, child: widget.child),
    ),
  );
}

class _Fold extends SingleChildRenderObjectWidget {
  const _Fold({required this.gone, super.child});

  final ValueListenable<double> gone;

  @override
  _RenderFold createRenderObject(BuildContext context) => _RenderFold(gone);
}

class _RenderFold extends RenderProxyBox {
  _RenderFold(this._gone);

  final ValueListenable<double> _gone;
  final LayerHandle<ClipRRectLayer> _cut = LayerHandle();

  double get _left => (size.height - _gone.value).clamp(0.0, size.height);

  // The words stay in the middle of what is left.
  double get _up => (_left - size.height) / 2;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _gone.addListener(_moved);
  }

  @override
  void detach() {
    _gone.removeListener(_moved);
    super.detach();
  }

  @override
  void dispose() {
    _cut.layer = null;
    super.dispose();
  }

  void _moved() {
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      Offset.zero & Size(size.width, _left);

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.translateByDouble(0, _up, 0, 1);

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      position.dy < _left && super.hitTest(result, position: position);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintOffset(
        offset: Offset(0, _up),
        position: position,
        hitTest: (result, at) => super.hitTestChildren(result, position: at),
      );

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    final left = _left;
    if (child == null || left <= 0.5) {
      _cut.layer = null;
      return;
    }
    if (left >= size.height) {
      _cut.layer = null;
      context.paintChild(child, offset);
      return;
    }
    final box = Offset.zero & Size(size.width, left);
    _cut.layer = context.pushClipRRect(
      needsCompositing,
      offset,
      box,
      RRect.fromRectAndRadius(box, Radius.circular(math.min(left / 2, 22))),
      (context, offset) => context.paintChild(child, offset + Offset(0, _up)),
      oldLayer: _cut.layer,
    );
  }
}

enum _Slot { bar, large, field }

// A bar that stays at the top of the page, with a large title and a field to
// search with under it that go with the page.
class _PinnedTitle
    extends SlottedMultiChildRenderObjectWidget<_Slot, RenderBox> {
  const _PinnedTitle({
    required this.bar,
    required this.large,
    required this.field,
    required this.onField,
  });

  final Widget bar;
  final Widget? large, field;

  // Told the field's height as it is laid out.
  final ValueChanged<double> onField;

  @override
  Iterable<_Slot> get slots => _Slot.values;

  @override
  Widget? childForSlot(_Slot slot) => switch (slot) {
    _Slot.bar => bar,
    _Slot.large => large,
    _Slot.field => field,
  };

  @override
  _RenderPinnedTitle createRenderObject(BuildContext context) =>
      _RenderPinnedTitle()..onField = onField;

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderPinnedTitle renderObject,
  ) => renderObject.onField = onField;
}

class _RenderPinnedTitle extends RenderSliver
    with
        RenderSliverHelpers,
        SlottedContainerRenderObjectMixin<_Slot, RenderBox>,
        HyperStill {
  late ValueChanged<double> onField;

  RenderBox get _bar => childForSlot(_Slot.bar)!;
  RenderBox? get _large => childForSlot(_Slot.large);
  RenderBox? get _field => childForSlot(_Slot.field);

  // The bar is painted last and hit first.
  @override
  Iterable<RenderBox> get children => [
    ?_field,
    ?_large,
    ?childForSlot(_Slot.bar),
  ];

  @override
  void setupParentData(RenderObject child) {
    if (child.parentData is! SliverPhysicalParentData) {
      child.parentData = SliverPhysicalParentData();
    }
  }

  static SliverPhysicalParentData _data(RenderBox child) =>
      child.parentData! as SliverPhysicalParentData;

  @override
  void performLayout() {
    final box = constraints.asBoxConstraints();
    final bar = _bar..layout(box, parentUsesSize: true);
    final large = _large?..layout(box, parentUsesSize: true);
    final field = _field?..layout(box, parentUsesSize: true);
    final barHeight = bar.size.height;
    final titleHeight = large?.size.height ?? 0;
    final fieldHeight = field?.size.height ?? 0;
    final largeHeight = titleHeight + fieldHeight;
    onField(fieldHeight);
    final gone = constraints.scrollOffset;
    final room = math.max(
      0.0,
      constraints.remainingPaintExtent - constraints.overlap,
    );
    // Where the end of a list gives way at the top, the bar stays and what is
    // under it moves.
    final pulled = math.max(0.0, -constraints.overlap);
    final foot = barHeight + math.max(0, largeHeight - gone) + pulled;
    final whole = barHeight + largeHeight;
    geometry = SliverGeometry(
      scrollExtent: whole,
      paintOrigin: constraints.overlap,
      paintExtent: foot.clamp(0.0, room),
      layoutExtent: (whole - gone).clamp(0.0, math.min(foot, room)),
      maxPaintExtent: whole + pulled,
      maxScrollObstructionExtent: barHeight,
      cacheExtent: calculateCacheOffset(constraints, from: 0, to: whole),
      hasVisualOverflow: true,
    );
    _data(bar).paintOffset = Offset.zero;
    // The field folds in its place, and only then the title goes.
    final up = math.max(0, gone - fieldHeight);
    if (large != null) {
      _data(large).paintOffset = Offset(0, barHeight - up + pulled);
    }
    if (field != null) {
      _data(field).paintOffset = Offset(
        0,
        barHeight + titleHeight - up + pulled,
      );
    }
  }

  @override
  double childMainAxisPosition(RenderBox child) => _data(child).paintOffset.dy;

  @override
  double? childScrollOffset(RenderObject child) => child == _bar
      ? 0
      : _bar.size.height + (child == _field ? _large?.size.height ?? 0 : 0);

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      _data(child).applyPaintTransform(transform);

  @override
  bool hitTestChildren(
    SliverHitTestResult result, {
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) {
    for (final child in [_bar, ?_large, ?_field]) {
      if (hitTestBoxChild(
        BoxHitTestResult.wrap(result),
        child,
        mainAxisPosition: mainAxisPosition,
        crossAxisPosition: crossAxisPosition,
      )) {
        return true;
      }
    }
    return false;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!geometry!.visible) return;
    for (final child in children) {
      context.paintChild(child, offset + _data(child).paintOffset);
    }
  }
}
