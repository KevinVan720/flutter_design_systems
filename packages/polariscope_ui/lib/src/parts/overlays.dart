import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/moulding.dart';
import '../material/item.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'button.dart';
import 'common.dart';
import 'field_room.dart';
import 'route_theme.dart';

export 'package:ui_core/ui_core.dart' show RawPopoverAlign;

/// The plate an anchored overlay is moulded as, dropping from its anchor
/// (or rising, above it) as it opens: it never fades, so the material keeps
/// its one program.
class _Plate extends StatelessWidget {
  const _Plate({
    required this.child,
    this.animation,
    this.above = false,
    this.radius,
    this.padding = const EdgeInsets.all(16),
    this.styles = const [],
  });

  /// The content, as the plate's own words.
  final Widget child;

  /// The part's style over its kind's on the theme.
  final List<PolariscopeStyle?> styles;
  final Animation<double>? animation;
  final bool above;
  final double? radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) =>
      dressed(context, styles, _build, ground: DressedGround.plate);

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    Widget plate = Moulding(
      mould: Mould(
        ground: c.raised,
        radius: radius ?? theme.shapes.plate,
        plate: true,
      ),
      child: Padding(
        padding:
            RawStyleOf(styles, const {}).padding(Directionality.of(context)) ??
            padding,
        child: DefaultTextStyle.merge(
          style: theme.textTheme.body.copyWith(color: c.ink),
          child: child,
        ),
      ),
    );
    final a = animation;
    if (a != null) {
      plate = SlideTransition(
        position: a.drive(
          Tween(begin: Offset(0, above ? 0.03 : -0.03), end: Offset.zero),
        ),
        child: plate,
      );
    }
    return plate;
  }
}

/// Words about [child] on a small plate above it, shown after the pointer
/// rests on it, on a long press, or while it has keyboard focus.
///
/// ```dart
/// PolariscopeTooltip(
///   message: 'Start a timer',
///   child: PolariscopeIconButton(
///     icon: const PolariscopeIcon(PolariscopeIcons.timer),
///     semanticLabel: 'Timer',
///     onPressed: () {},
///   ),
/// )
/// ```
///
/// {@category Overlays}
class PolariscopeTooltip extends StatelessWidget {
  /// [child] with a tooltip reading [message] (or showing [richMessage]).
  const PolariscopeTooltip({
    super.key,
    this.message,
    this.richMessage,
    required this.child,
    this.style,
  }) : assert(message != null || richMessage != null);

  /// The words.
  final String? message;

  /// Styled words, in place of [message] on screen.
  final Widget? richMessage;

  /// What the tooltip is about.
  final Widget child;

  /// Its style over [PolariscopeThemeData.tooltipStyle]: `backgroundColor` (its
  /// plate), `foregroundColor` and `textStyle` (its words), `borderRadius`,
  /// `padding`, and its own light ([PolariscopeBands.asStyle],
  /// [PolariscopeEffects.asStyle]).
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    return RawTooltipSemantics(
      child: RawTooltipPlacement(
        placement: const RawPopoverPlacement(
          side: RawPopoverSide.above,
          align: RawPopoverAlign.center,
          gap: 6,
          matchAnchorWidth: false,
          maxWidth: 280,
          preferredExtent: 48,
        ),
        builder: (context, positionDelegate) => RawTooltip(
          semanticsTooltip: message,
          hoverDelay: const Duration(milliseconds: 500),
          positionDelegate: positionDelegate,
          tooltipBuilder: (context, animation) => ExcludeSemantics(
            excluding: message != null,
            child: _Plate(
              animation: animation,
              above: true,
              radius: theme.shapes.small,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              styles: [style, theme.tooltipStyle],
              child: Builder(
                builder: (context) {
                  final own = PolariscopeTheme.of(context);
                  return relieved(
                    richMessage ?? Text(message!),
                    own.textTheme.small.copyWith(color: own.colors.ink),
                    maxLines: 4,
                  );
                },
              ),
            ),
          ),
          child: RawTooltipFocusTrigger(child: child),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('message', message));
  }
}

RawPopoverPlacement _placementOf(RawPopoverAlign align) => RawPopoverPlacement(
  align: align,
  gap: 8,
  margin: 12,
  matchAnchorWidth: false,
  maxWidth: 360,
  preferredExtent: 240,
);

/// A plate of [content] that opens from a key: [builder] builds the key
/// from the popover's anchor (call its `toggle`). A press outside or
/// Escape closes it, and focus goes back to the key.
///
/// ```dart
/// PolariscopePopover(
///   semanticLabel: 'Filters',
///   builder: (context, anchor) => PolariscopeButton(
///     onPressed: anchor.toggle,
///     child: const Text('Filters'),
///   ),
///   content: (context, close) => const Text('Only open tasks'),
/// )
/// ```
///
/// {@category Overlays}
class PolariscopePopover extends StatelessWidget {
  /// A popover of [content] opened by [builder]'s key.
  const PolariscopePopover({
    super.key,
    required this.builder,
    required this.content,
    this.semanticLabel,
    this.align = RawPopoverAlign.start,
    this.width = 320,
    this.style,
  });

  /// Builds the key that opens the popover.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// The plate's content; `close` closes it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How it lines up with what opens it: with its start, its middle or its end.
  /// At the end of a page a popover that ends with its button is
  /// [RawPopoverAlign.end].
  final RawPopoverAlign align;

  /// The plate's widest.
  final double width;

  /// Its style over [PolariscopeThemeData.popoverStyle]: `backgroundColor` (its
  /// plate), `foregroundColor` and `textStyle` (its words), `borderRadius`,
  /// `padding`, and its own light ([PolariscopeBands.asStyle],
  /// [PolariscopeEffects.asStyle]).
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    semanticLabel: semanticLabel,
    placement: _placementOf(align),
    anchorBuilder: builder,
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: info.maxSize.height,
      ),
      child: _Plate(
        animation: info.animation,
        above: info.side == RawPopoverSide.above,
        styles: [style, PolariscopeTheme.of(context).popoverStyle],
        child: RawScrollingBody(
          minChildHeight: polariscopeFieldRoom(context),
          child: AppContent.builder(
            builder: (context) => content(context, info.close),
          ),
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('width', width));
  }
}

/// A preview plate that opens while the pointer rests on [child] (or it
/// has keyboard focus): a person's card over their name.
///
/// ```dart
/// PolariscopeHoverCard(
///   card: (context) => const Text('Ada Lovelace, analyst'),
///   child: const Text('@ada'),
/// )
/// ```
///
/// {@category Overlays}
class PolariscopeHoverCard extends StatelessWidget {
  /// [child] previewing [card].
  const PolariscopeHoverCard({
    super.key,
    required this.card,
    required this.child,
    this.width = 300,
    this.style,
  });

  /// The preview.
  final WidgetBuilder card;

  /// What the pointer rests on.
  final Widget child;

  /// The plate's widest.
  final double width;

  /// Its style over [PolariscopeThemeData.popoverStyle]: as
  /// [PolariscopePopover.style].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    placement: _placementOf(RawPopoverAlign.start),
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: info.maxSize.height,
      ),
      child: _Plate(
        animation: info.animation,
        above: info.side == RawPopoverSide.above,
        styles: [style, PolariscopeTheme.of(context).popoverStyle],
        child: SingleChildScrollView(child: AppContent.builder(builder: card)),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('width', width));
  }
}

/// Lays its child out [overhang] larger than itself and paints it shifted
/// by it, unclipped: a sheet's plate runs on past the screen's edge, so
/// only the corners away from that edge are rounded.
class _Overhang extends SingleChildRenderObjectWidget {
  const _Overhang({required this.overhang, super.child});

  final EdgeInsets overhang;

  @override
  _RenderOverhang createRenderObject(BuildContext context) =>
      _RenderOverhang(overhang);

  @override
  void updateRenderObject(BuildContext context, _RenderOverhang renderObject) {
    renderObject.overhang = overhang;
  }
}

class _RenderOverhang extends RenderShiftedBox {
  _RenderOverhang(this._overhang) : super(null);

  EdgeInsets _overhang;
  set overhang(EdgeInsets value) {
    if (value == _overhang) return;
    _overhang = value;
    markNeedsLayout();
  }

  // The child's constraints: the box's, grown by the overhang.
  BoxConstraints _inner(BoxConstraints c) {
    final o = _overhang;
    return BoxConstraints(
      minWidth: c.minWidth + o.horizontal,
      maxWidth: c.maxWidth + o.horizontal,
      minHeight: c.minHeight + o.vertical,
      maxHeight: c.maxHeight + o.vertical,
    );
  }

  // The box's size round a child of [inner] size.
  Size _outer(BoxConstraints c, Size inner) => c.constrain(
    Size(
      math.max(0.0, inner.width - _overhang.horizontal),
      math.max(0.0, inner.height - _overhang.vertical),
    ),
  );

  // The box's extent along one axis, from the child's at [extent] plus the
  // overhang across.
  double _less(
    double extent,
    double across,
    double overhang,
    double Function(double) child,
  ) => math.max(0.0, child(extent + across) - overhang);

  @override
  double computeMinIntrinsicWidth(double height) {
    final box = child;
    return box == null
        ? 0
        : _less(
            height,
            _overhang.vertical,
            _overhang.horizontal,
            box.getMinIntrinsicWidth,
          );
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    final box = child;
    return box == null
        ? 0
        : _less(
            height,
            _overhang.vertical,
            _overhang.horizontal,
            box.getMaxIntrinsicWidth,
          );
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    final box = child;
    return box == null
        ? 0
        : _less(
            width,
            _overhang.horizontal,
            _overhang.vertical,
            box.getMinIntrinsicHeight,
          );
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final box = child;
    return box == null
        ? 0
        : _less(
            width,
            _overhang.horizontal,
            _overhang.vertical,
            box.getMaxIntrinsicHeight,
          );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final box = child;
    if (box == null) return constraints.smallest;
    return _outer(constraints, box.getDryLayout(_inner(constraints)));
  }

  @override
  void performLayout() {
    final box = child;
    if (box == null) {
      size = constraints.smallest;
      return;
    }
    box.layout(_inner(constraints), parentUsesSize: true);
    size = _outer(constraints, box.size);
    (box.parentData! as BoxParentData).offset = Offset(
      -_overhang.left,
      -_overhang.top,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      size.contains(position) &&
      (hitTestChildren(result, position: position) || hitTestSelf(position));
}

/// The grip at a bottom sheet's top: drag it, or press it to step the
/// sheet's height.
class _Grip extends StatelessWidget {
  const _Grip();

  @override
  Widget build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    return RawBottomSheetDragHandle(
      builder: (context, states) {
        final lit =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.dragged);
        return SizedBox(
          height: 24,
          child: Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: focusedIn(states)
                    ? c.key
                    : lit
                    ? c.inkSoft
                    : c.inkFaint,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A sheet's title and its close key.
class _Heading extends StatelessWidget {
  const _Heading({required this.title, required this.onClose});

  final Widget? title;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final heading = title;
    final close = onClose;
    return Row(
      children: [
        Expanded(
          child: heading == null
              ? const SizedBox.shrink()
              : Semantics(
                  header: true,
                  child: relieved(
                    heading,
                    theme.textTheme.title.copyWith(color: theme.colors.ink),
                    maxLines: 2,
                  ),
                ),
        ),
        if (close != null) ...[
          const Gap(8),
          PolariscopeIconButton(
            flat: true,
            small: true,
            icon: const PolariscopeIcon(PolariscopeIcons.close),
            semanticLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
            onPressed: close,
          ),
        ],
      ],
    );
  }
}

/// A sheet's body: heading, the content scrolling, the footer's keys.
Widget _sheetBody(
  BuildContext context, {
  required Widget child,
  required Widget? title,
  required VoidCallback? onClose,
  required List<Widget> footer,
  ScrollController? scrollController,
  bool grip = false,
  bool expand = false,
}) {
  final theme = PolariscopeTheme.of(context);
  return RawScrollingBody(
    controller: scrollController,
    expand: expand,
    minChildHeight: polariscopeFieldRoom(context),
    top: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (grip) const _Grip() else const SizedBox(height: 16),
        if (title != null || onClose != null)
          _Heading(title: title, onClose: onClose),
      ],
    ),
    bottom: footer.isEmpty
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: AppContent.all(footer),
            ),
          ),
    child: Padding(
      padding: EdgeInsets.only(top: title != null || onClose != null ? 8 : 0),
      child: DefaultTextStyle.merge(
        style: theme.textTheme.body.copyWith(color: theme.colors.ink),
        child: AppContent(child: child),
      ),
    ),
  );
}

/// A bottom sheet's plate: it rises from the screen's foot, its grip at the
/// top, then [title], the content and the [footer]'s keys. In the middle of a
/// wide window it is whole and has no grip. Show it with
/// [showPolariscopeBottomSheet].
///
/// {@category Overlays}
class PolariscopeSheet extends StatelessWidget {
  /// A sheet holding [child].
  const PolariscopeSheet({
    super.key,
    required this.child,
    this.title,
    this.footer = const [],
    this.onClose,
    this.scrollController,
    this.style,
  });

  /// The content.
  final Widget child;

  /// The heading.
  final Widget? title;

  /// Keys at the foot.
  final List<Widget> footer;

  /// Closes the sheet: a close key in the heading when given.
  final VoidCallback? onClose;

  /// The content's scroll controller, so a drag hands over to the sheet.
  final ScrollController? scrollController;

  /// Its style over [PolariscopeThemeData.sheetStyle]: `backgroundColor` (its
  /// plate), `foregroundColor` and `textStyle` (its words), `borderRadius`, and
  /// its own light ([PolariscopeBands.asStyle], [PolariscopeEffects.asStyle]).
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).sheetStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final r = radiusOf(
      RawStyleOf([style, theme.sheetStyle], const {}),
      theme.shapes.dialog,
      Directionality.of(context),
    );
    // How far the plate runs on past the screen's foot.
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    final past = dialog ? 0.0 : r;
    return _Overhang(
      overhang: EdgeInsets.only(bottom: past),
      child: Moulding(
        mould: Mould(ground: theme.colors.raised, radius: r, plate: true),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, past),
          child: SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 20),
            child: _sheetBody(
              context,
              child: child,
              title: title,
              onClose: onClose,
              footer: footer,
              scrollController: scrollController,
              grip: !dialog,
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows [builder]'s content on a [PolariscopeSheet] rising from the
/// screen's foot; it drags to its [snapSizes] and down to close. In a window
/// [dialogFrom] wide it stands in the middle, as a dialog; null keeps it at the
/// foot there too.
///
/// {@category Overlays}
Future<T?> showPolariscopeBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> footer = const [],
  String? semanticLabel,
  bool barrierDismissible = true,
  List<double>? snapSizes,
  double maxWidth = 640,
  double? dialogFrom = 600,
}) {
  final theme = PolariscopeTheme.of(context);
  final dressed = polariscopeRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      // Clear of a phone's status bar, and over its navigation bar.
      useSafeArea: true,
      coversNavigationBar: true,
      dialogFrom: dialogFrom,
      snapSizes: snapSizes,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, details) => dressed(
        Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: PolariscopeSheet(
              title: title,
              footer: footer,
              onClose: details.close,
              scrollController: details.scrollController,
              child: Builder(builder: builder),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A side sheet's plate, running the screen's height at its [edge]. Show it
/// with [showPolariscopeSideSheet].
///
/// {@category Overlays}
class PolariscopeSideSheet extends StatelessWidget {
  /// A side sheet holding [child].
  const PolariscopeSideSheet({
    super.key,
    required this.child,
    this.title,
    this.footer = const [],
    this.onClose,
    this.edge = RawSheetEdge.end,
    this.style,
  });

  /// The content.
  final Widget child;

  /// The heading.
  final Widget? title;

  /// Keys at the foot.
  final List<Widget> footer;

  /// Closes the sheet: a close key in the heading when given.
  final VoidCallback? onClose;

  /// The edge it stands at.
  final RawSheetEdge edge;

  /// Its style over [PolariscopeThemeData.sheetStyle]: as
  /// [PolariscopeSheet.style].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).sheetStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final direction = Directionality.of(context);
    final r = radiusOf(
      RawStyleOf([style, theme.sheetStyle], const {}),
      theme.shapes.dialog,
      direction,
    );
    final ltr = direction == TextDirection.ltr;
    final atLeft = (edge == RawSheetEdge.start) == ltr;
    return _Overhang(
      overhang: EdgeInsets.only(
        left: atLeft ? r : 0,
        right: atLeft ? 0 : r,
        top: r,
        bottom: r,
      ),
      child: Moulding(
        mould: Mould(ground: theme.colors.raised, radius: r, plate: true),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            atLeft ? r + 20 : 20,
            r,
            atLeft ? 20 : r + 20,
            r,
          ),
          child: SafeArea(
            minimum: const EdgeInsets.only(bottom: 20),
            child: _sheetBody(
              context,
              child: child,
              title: title,
              onClose: onClose,
              footer: footer,
              expand: true,
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows [builder]'s content on a [PolariscopeSideSheet] sliding in at
/// [edge]; it drags back out to close.
///
/// {@category Overlays}
Future<T?> showPolariscopeSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> footer = const [],
  String? semanticLabel,
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 380,
  bool barrierDismissible = true,
}) {
  final theme = PolariscopeTheme.of(context);
  final dressed = polariscopeRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      edge: edge,
      width: width,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, sheet) => dressed(
        PolariscopeSideSheet(
          title: title,
          footer: footer,
          edge: edge,
          onClose: sheet.close,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

/// One choice of an action sheet.
///
/// {@category Overlays}
@immutable
class PolariscopeSheetAction {
  /// A choice reading [label] that does [onPressed].
  const PolariscopeSheetAction(
    this.label, {
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// Its words.
  final String label;

  /// What it does, once the sheet has closed.
  final VoidCallback onPressed;

  /// An icon before the words.
  final Widget? icon;

  /// Whether it destroys something: its words in the danger ink.
  final bool isDestructiveAction;
}

/// A short list of choices about one thing, on a plate at the screen's
/// foot, with Cancel on a plate of its own under it. Show it with
/// [showPolariscopeActionSheet].
///
/// {@category Overlays}
class PolariscopeActionSheet extends StatelessWidget {
  /// A sheet of [actions].
  const PolariscopeActionSheet({
    super.key,
    required this.actions,
    required this.onCancel,
    this.title,
    this.message,
    this.cancelLabel,
    this.style,
  });

  /// The choices.
  final List<PolariscopeSheetAction> actions;

  /// Closes the sheet with no choice.
  final VoidCallback onCancel;

  /// What the choices are about.
  final Widget? title;

  /// More about it.
  final Widget? message;

  /// Cancel's words; the localized "Cancel" when null.
  final Widget? cancelLabel;

  /// Its style over [PolariscopeThemeData.actionSheetStyle]: `backgroundColor`
  /// (its plate), `foregroundColor` and `textStyle` (its words),
  /// `borderRadius`, and its own light ([PolariscopeBands.asStyle],
  /// [PolariscopeEffects.asStyle]).
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).actionSheetStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final head = title;
    final more = message;
    Widget plate(Widget child) => Moulding(
      mould: Mould(ground: c.raised, radius: theme.shapes.dialog, plate: true),
      child: Padding(padding: const EdgeInsets.all(6), child: child),
    );
    return SafeArea(
      top: false,
      // Room at the screen's foot; round a dialog the route leaves it.
      minimum: EdgeInsets.all(RawBottomSheetRoute.isDialogOf(context) ? 0 : 12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // More choices than fit scroll under the title.
            Flexible(
              child: plate(
                RawScrollingBody(
                  minChildHeight: polariscopeFieldRoom(context),
                  top: head == null && more == null
                      ? null
                      : Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                          child: Column(
                            children: [
                              if (head != null)
                                Semantics(
                                  header: true,
                                  child: relieved(
                                    head,
                                    theme.textTheme.label.copyWith(
                                      color: c.inkSoft,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              if (more != null)
                                relieved(
                                  more,
                                  theme.textTheme.small.copyWith(
                                    color: c.inkSoft,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 4,
                                ),
                            ],
                          ),
                        ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final a in actions)
                        _SheetRow(
                          label: Text(a.label),
                          icon: a.icon,
                          ink: a.isDestructiveAction ? c.danger : c.ink,
                          onPressed: a.onPressed,
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            plate(
              _SheetRow(
                label: cancelLabel ?? Text(words.cancelButtonLabel),
                ink: c.ink,
                strong: true,
                onPressed: onCancel,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('actions', actions.length));
  }
}

/// One row of an action sheet: lit under the pointer or the keyboard.
class _SheetRow extends StatelessWidget {
  const _SheetRow({
    required this.label,
    required this.ink,
    required this.onPressed,
    this.icon,
    this.strong = false,
  });

  final Widget label;
  final Widget? icon;
  final Color ink;
  final VoidCallback onPressed;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      builder: (context, states, _) {
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: MouldedItem(
            states: states,
            radius: theme.shapes.control,
            inset: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: IconTheme.merge(
                data: IconThemeData(color: ink, size: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[icon!, const Gap(10)],
                    Flexible(
                      child: relieved(
                        label,
                        theme.textTheme.body.copyWith(
                          color: ink,
                          fontVariations: [
                            FontVariation.weight(strong ? 620 : 520),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Shows a [PolariscopeActionSheet] of [actions] at the screen's foot, and in
/// the middle of a window [dialogFrom] wide; the chosen action runs once the
/// sheet has closed.
///
/// {@category Overlays}
Future<void> showPolariscopeActionSheet({
  required BuildContext context,
  required List<PolariscopeSheetAction> actions,
  Widget? title,
  Widget? message,
  Widget? cancelLabel,
  String? semanticLabel,
  double? dialogFrom = 600,
}) async {
  final theme = PolariscopeTheme.of(context);
  final dressed = polariscopeRouteTheme(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<PolariscopeSheetAction>(
        RawBottomSheetRoute<PolariscopeSheetAction>(
          // Clear of a phone's status bar, and over its navigation bar.
          useSafeArea: true,
          coversNavigationBar: true,
          dialogFrom: dialogFrom,
          barrierColor: theme.colors.scrim,
          semanticLabel: semanticLabel,
          builder: (context, details) => dressed(
            Align(
              alignment: Alignment.bottomCenter,
              heightFactor: 1,
              // The choices hand a drag at their top to the sheet.
              child: PrimaryScrollController(
                controller: details.scrollController,
                automaticallyInheritForPlatforms: TargetPlatform.values.toSet(),
                child: PolariscopeActionSheet(
                  title: title,
                  message: message,
                  cancelLabel: cancelLabel,
                  onCancel: details.close,
                  actions: [
                    for (final a in actions)
                      PolariscopeSheetAction(
                        a.label,
                        icon: a.icon,
                        isDestructiveAction: a.isDestructiveAction,
                        onPressed: () => Navigator.of(context).pop(a),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
  chosen?.onPressed();
}

/// One stop of a [PolariscopeTour]: a part of the page and words about it.
///
/// {@category Overlays}
@immutable
class PolariscopeTourStep {
  /// A stop at [target] titled [title].
  const PolariscopeTourStep({
    this.target,
    required this.title,
    this.body,
    this.semanticLabel,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The part it points at; null centres the card.
  final GlobalKey? target;

  /// The card's heading.
  final Widget title;

  /// More words.
  final Widget? body;

  /// What a screen reader says for the step.
  final String? semanticLabel;

  /// Which side of the target the card stands.
  final RawPopoverSide side;

  /// Whether the target takes presses during the step.
  final bool targetInteractive;
}

/// A walk through the page's parts: the page dims except round the step's
/// target, and a plate beside it explains it, with Skip, Back and Next.
///
/// {@category Overlays}
class PolariscopeTour extends StatelessWidget {
  /// A tour of [steps] over [child], at [step] (null when not running).
  const PolariscopeTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
    this.style,
  });

  /// The stops, in order.
  final List<PolariscopeTourStep> steps;

  /// The stop shown, or null.
  final int? step;

  /// Called with the next stop, or null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// The page.
  final Widget child;

  /// Called when the last step's Done is pressed.
  final VoidCallback? onFinish;

  /// Called when the tour is skipped.
  final VoidCallback? onSkip;

  /// Its style over [PolariscopeThemeData.tourStyle]: `backgroundColor` (its
  /// plate), `foregroundColor` and `textStyle` (its words), `borderRadius`,
  /// `padding`, and its own light ([PolariscopeBands.asStyle],
  /// [PolariscopeEffects.asStyle]).
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.semanticLabel,
            placement: RawPopoverPlacement(
              side: s.side,
              align: RawPopoverAlign.start,
              gap: 12,
              margin: 12,
              matchAnchorWidth: false,
              maxWidth: 340,
            ),
            padding: const EdgeInsets.all(6),
            radius: theme.shapes.control,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
      barrierBuilder: (context, hole, radius) => CustomPaint(
        size: Size.infinite,
        painter: _Scrim(theme.colors.scrim, hole, radius),
      ),
      cardBuilder: (context, details) => PolariscopeTheme(
        data: theme,
        child: _TourCard(
          step: steps[details.step],
          details: details,
          styles: [style, theme.tourStyle],
        ),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('steps', steps.length))
      ..add(IntProperty('step', step));
  }
}

/// The page dimmed round a clear [hole].
class _Scrim extends CustomPainter {
  const _Scrim(this.color, this.hole, this.radius);

  final Color color;
  final Rect? hole;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRect(Offset.zero & size);
    final h = hole;
    if (h != null) {
      path
        ..addRRect(RRect.fromRectAndRadius(h, Radius.circular(radius)))
        ..fillType = PathFillType.evenOdd;
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Scrim old) =>
      old.color != color || old.hole != hole || old.radius != radius;
}

class _TourCard extends StatelessWidget {
  const _TourCard({
    required this.step,
    required this.details,
    required this.styles,
  });

  final List<PolariscopeStyle?> styles;
  final PolariscopeTourStep step;
  final RawTourDetails details;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 340),
    child: _Plate(
      animation: details.animation,
      above: details.side == RawPopoverSide.above,
      styles: styles,
      child: Builder(builder: _content),
    ),
  );

  Widget _content(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final body = step.body;
    final back = details.back;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReliefText(
          details.stepLabel,
          style: theme.textTheme.caption.copyWith(color: c.inkSoft),
        ),
        const SizedBox(height: 4),
        Semantics(
          header: true,
          child: relieved(
            step.title,
            theme.textTheme.title.copyWith(color: c.ink),
            maxLines: 3,
          ),
        ),
        if (body != null) ...[
          const SizedBox(height: 6),
          relieved(
            body,
            theme.textTheme.body.copyWith(color: c.inkSoft),
            maxLines: 8,
          ),
        ],
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: [
            if (!details.isLast)
              PolariscopeButton.text(
                onPressed: details.skip,
                child: Text(words.tourSkipButtonLabel),
              ),
            if (back != null)
              PolariscopeButton(
                onPressed: back,
                child: Text(words.backButtonTooltip),
              ),
            PolariscopeButton.primary(
              autofocus: true,
              onPressed: details.next,
              child: Text(
                details.isLast
                    ? words.doneButtonLabel
                    : words.tourNextButtonLabel,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
