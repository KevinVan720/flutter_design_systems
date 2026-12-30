/// Pictures over the whole screen.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/end_glyph.dart';
import '../../parts/state_face.dart';
import '../../parts/styled.dart';
import '../../style.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../icon-button/icon_button.dart';
import '../structure/structure.dart';
import '../work-mark/work_mark.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

// From this width on there is room for buttons beside a picture.
const double _wideFrom = 700;

// The most the line under a picture runs.
const double _lineWidth = 760;

/// A small picture that opens the image viewer.
///
/// ```dart
/// const AspectRatio(aspectRatio: 3 / 2, child: LedgerThumbnail(images: [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')], index: 0))
/// ```
class LedgerThumbnail extends StatelessWidget {
  /// The picture at [index] of [images].
  const LedgerThumbnail({
    super.key,
    required this.images,
    required this.index,
    this.child,
    this.onPressed,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The pictures the viewer shows.
  final List<RawViewerImage> images;

  /// The index of this picture.
  final int index;

  /// What is shown in place of the picture.
  final Widget? child;

  /// Called when pressed; null opens the viewer.
  final VoidCallback? onPressed;

  /// The name for a screen reader; null reads the picture's title.
  final String? semanticLabel;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Its style, over [LedgerComponentThemes.media]. `backgroundColor` is what
  /// is behind the picture.
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `shape`, `borderRadius`,
  /// `corners`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.media], const {});
    final corners = ledgerRadius(
      t,
      so,
      RawCorner.small,
    ).resolve(Directionality.of(context));
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: corners,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showLedgerImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      builder: (context, states, picture) => LedgerStateSurface(
        states: states,
        borderRadius: corners,
        child: DecoratedBox(
          decoration: RawBoxDecoration(
            color: so.backgroundColor ?? t.surfaceAlt,
            borderRadius: corners,
            boxShadow: so.lift(null),
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: corners,
              border: Border.fromBorderSide(
                so.side ??
                    BorderSide(
                      color:
                          so.sideColor ??
                          (states.contains(WidgetState.hovered)
                              ? t.borderStrong
                              : t.border),
                    ),
              ),
            ),
            child: ClipRRect(
              borderRadius: corners,
              child: SizedBox.expand(child: child ?? picture),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawViewerImage>('images', images))
      ..add(IntProperty('index', index))
      ..add(DiagnosticsProperty<Widget>('child', child, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows [images] over the whole screen, beginning with the one at
/// [initialIndex]. The result is the index of the last one shown.
///
/// [actionsBuilder] adds buttons for the picture that is shown, such as one to
/// share it.
///
/// ```dart
/// showLedgerImageViewer(context, images: photos, actionsBuilder: (context, index) => [LedgerIconButton(const Icon(LucideIcons.share), semanticLabel: 'Share', onPressed: () {})])
/// ```
Future<int?> showLedgerImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final t = context.ledgerTheme;
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget dressed(Widget child) => themes.wrap(
    DefaultTextStyle(style: t.body.colored(t.textPrimary), child: child),
  );
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      paddingOf: (context, size) => _paddingOf(context, size, t),
      loadingBuilder: (context, progress) =>
          dressed(const LedgerWorkMark(state: RawWorkState.working, size: 28)),
      errorBuilder: (context, retry) => dressed(_Failed(retry: retry)),
      layoutBuilder: (context, details, pictures) => dressed(
        _Layout(
          details: details,
          pictures: pictures,
          actionsBuilder: actionsBuilder,
        ),
      ),
    ),
  );
}

const double _headHeight = 56;

// The foot's height: its words grow with the reader's text.
double _footHeight(BuildContext context, LedgerThemeData t) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) =>
      scaler.scale(style.fontSize ?? 16) * (style.height ?? 1.4);
  return line(t.rowTitle) +
      line(t.bodySmall) +
      2 * LedgerSpacing.s12 +
      LedgerSpacing.s4;
}

EdgeInsets _paddingOf(BuildContext context, Size size, LedgerThemeData t) {
  final edge = MediaQuery.paddingOf(context);
  final wide = size.width > _wideFrom;
  final side = wide ? 80.0 : 0.0;
  return EdgeInsets.fromLTRB(
    math.max(side, edge.left),
    edge.top + _headHeight,
    math.max(side, edge.right),
    edge.bottom + _footHeight(context, t) + (wide ? LedgerSpacing.s16 : 0),
  );
}

class _Layout extends StatelessWidget {
  const _Layout({
    required this.details,
    required this.pictures,
    required this.actionsBuilder,
  });

  final RawImageViewerDetails details;
  final Widget pictures;
  final List<Widget> Function(BuildContext context, int index)? actionsBuilder;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([t.components.imageViewer], const {});
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final wide = MediaQuery.sizeOf(context).width > _wideFrom;
    final paper = so.backgroundColor ?? t.background;
    final motion = LedgerMotion.of(context);
    // Both ends go when they are not wanted.
    Widget shown(Widget child) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: AnimatedOpacity(
          opacity: details.showsControls ? 1 : 0,
          duration: motion.baseDuration,
          curve: motion.baseCurve,
          child: child,
        ),
      ),
    );
    Widget turn(String label, RawGlyph role, IconData icon, VoidCallback? go) =>
        Center(
          child: shown(
            LedgerIconButton.outlined(
              LedgerRoleGlyph(role, icon),
              semanticLabel: label,
              onPressed: go,
            ),
          ),
        );
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: ColoredBox(color: paper),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            ColoredBox(
              color: paper,
              child: Padding(
                padding: EdgeInsets.only(
                  top: edge.top,
                  left: edge.left + LedgerSpacing.s12,
                  right: edge.right + LedgerSpacing.s12,
                ),
                child: SizedBox(
                  height: _headHeight,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: LedgerSpacing.s4,
                    children: [
                      ...?actionsBuilder?.call(context, details.index),
                      if (details.hasMouse) ...[
                        LedgerIconButton(
                          const Icon(LucideIcons.minus),
                          semanticLabel: words.zoomOutTooltip,
                          onPressed: details.zoomOut,
                        ),
                        LedgerIconButton(
                          const Icon(LucideIcons.plus),
                          semanticLabel: words.zoomInTooltip,
                          onPressed: details.zoomIn,
                        ),
                      ],
                      LedgerIconButton(
                        const LedgerRoleGlyph(RawGlyph.close, LucideIcons.x),
                        semanticLabel: words.closeButtonLabel,
                        onPressed: details.close,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (details.hasMouse && wide && details.count > 1) ...[
          PositionedDirectional(
            start: LedgerSpacing.s20,
            top: 0,
            bottom: 0,
            child: turn(
              words.previousImageTooltip,
              RawGlyph.chevronStart,
              LucideIcons.chevronLeft,
              details.previous,
            ),
          ),
          PositionedDirectional(
            end: LedgerSpacing.s20,
            top: 0,
            bottom: 0,
            child: turn(
              words.nextImageTooltip,
              RawGlyph.chevronEnd,
              LucideIcons.chevronRight,
              details.next,
            ),
          ),
        ],
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: shown(
            ColoredBox(
              color: paper,
              child: Padding(
                padding: EdgeInsets.only(
                  left: edge.left,
                  right: edge.right,
                  bottom: edge.bottom,
                ),
                child: _Plate(details: details, so: so),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// The line of the image shown in the list of plates: its title, the dot leader
// and its place, under a dark rule, and its caption below.
class _Plate extends StatelessWidget {
  const _Plate({required this.details, required this.so});

  final RawImageViewerDetails details;
  final RawStyleOf so;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final image = details.image;
    final title = image.title;
    final caption = image.caption;
    return Center(
      heightFactor: 1,
      child: Container(
        width: _lineWidth,
        height: _footHeight(context, t),
        margin: const EdgeInsets.symmetric(horizontal: LedgerSpacing.s20),
        padding: const EdgeInsets.only(top: LedgerSpacing.s12),
        decoration: BoxDecoration(
          border: Border(
            top: so.side ?? BorderSide(color: so.sideColor ?? t.headRule),
          ),
        ),
        // The picture says all of it to a screen reader.
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: LedgerSpacing.s4,
            children: [
              Row(
                spacing: LedgerSpacing.s8,
                children: [
                  if (title != null)
                    Flexible(
                      flex: 20,
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: so.textStyleIn(
                          t.rowTitle,
                          so.foregroundColor ?? t.textPrimary,
                        ),
                      ),
                    ),
                  if (details.count > 1) ...[
                    const Expanded(child: LedgerLeaderFill()),
                    Text(
                      RawWidgetsLocalizations.of(context)
                          .positionLabel(details.index + 1, details.count),
                      style: t.meta.colored(t.textSecondary),
                    ),
                  ],
                ],
              ),
              if (caption != null)
                Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodySmall.colored(t.textSecondary),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// What stands in the place of a picture that did not load.
class _Failed extends StatelessWidget {
  const _Failed({required this.retry});

  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: LedgerSpacing.s16,
      children: [
        Text(
          words.imageErrorLabel,
          textAlign: TextAlign.center,
          style: t.body.colored(t.textSecondary),
        ),
        LedgerButton(Text(words.retryButtonLabel), onPressed: retry),
      ],
    );
  }
}
