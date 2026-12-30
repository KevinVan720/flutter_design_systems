import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'spin.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

const Color _white = Color(0xFFFFFFFF);

/// A picture that opens large when it is pressed: one of [images], as large as
/// the box it is given. An eye comes over it while a pointer rests on it.
///
/// The viewer opens out of it, and closes into the picture shown last.
///
/// ```dart
/// const AspectRatio(
///   aspectRatio: 3 / 2,
///   child: AntImage(
///     images: [
///       RawViewerImage(
///         AssetImage('images/walk.jpg'),
///         title: 'A path through birch trees',
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Display}
class AntImage extends StatelessWidget {
  /// The picture `images[index]`.
  const AntImage({
    super.key,
    required this.images,
    this.index = 0,
    this.child,
    this.coverText,
    this.onPressed,
    this.semanticLabel,
    this.focusNode,
    this.style,
  });

  /// The pictures the viewer turns through.
  final List<RawViewerImage> images;

  /// Which of them this is.
  final int index;

  /// Your own small picture, in place of the image's.
  final Widget? child;

  /// A word beside the eye.
  final String? coverText;

  /// What a press does; it opens the viewer when null.
  final VoidCallback? onPressed;

  /// What a screen reader says; the picture's title when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its look over [AntThemeData.imageStyle]: the corner, the ground while
  /// there is no picture, and the words and the icon over it.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).imageStyle];
    final corners =
        AntPart(
          context,
          layers,
          const {},
        ).look.borderRadius?.resolve(Directionality.of(context)) ??
        BorderRadius.zero;
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: corners,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      onPressed:
          onPressed ??
          () => showAntImageViewer(
            context: context,
            images: images,
            initialIndex: index,
          ),
      builder: (context, states, picture) {
        final part = AntPart(context, layers, states);
        final words = coverText;
        final ink = part.ink(_white);
        final covered = !part.isMobile && (part.isHovered || part.isFocused);
        return AntPressable(
          minSize: Size.zero,
          child: part.surface(
            AntFace(
              fill: Color.alphaBlend(
                part.colors.fillTertiary,
                part.colors.container,
              ),
              corners: corners,
            ),
            child: ClipRRect(
              borderRadius: corners,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  child ?? picture,
                  IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: covered ? 1 : 0,
                      duration: rawReduceMotionOf(context)
                          ? Duration.zero
                          : antSlow,
                      child: ColoredBox(
                        color: const Color(0x4D000000),
                        child: Center(
                          child: AntWords(
                            style: part.text(part.type.base, ink),
                            icon: part.iconInk(ink),
                            iconSize: part.look.iconSize,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 4,
                              children: [
                                const AntIcon(AntIcons.eyeOutlined),
                                if (words != null) Flexible(child: Text(words)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('images', images.length))
      ..add(IntProperty('index', index))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// Shows [images] over the whole app, one at a time, from the [initialIndex]th
/// on: turned with a swipe or the arrow keys, zoomed with a pinch, a double tap
/// or the wheel, put away with a pull, Escape, Space or its cross. Completes
/// with the index of the picture shown last.
///
/// [actionsBuilder] adds buttons to the bar at the foot for the picture shown,
/// each an [AntViewerAction].
///
/// ```dart
/// showAntImageViewer(
///   context: context,
///   images: photos,
///   actionsBuilder: (context, index) => [
///     AntViewerAction(
///       icon: const AntIcon(AntIcons.downloadOutlined),
///       semanticLabel: 'Download',
///       onPressed: () => save(photos[index]),
///     ),
///   ],
/// );
/// ```
///
/// {@category Display}
Future<int?> showAntImageViewer({
  required BuildContext context,
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget own(WidgetBuilder build) => themes.wrap(
    Builder(
      builder: (context) => DefaultTextStyle(
        style: AntTheme.of(context).textTheme.base
            .copyWith(color: _white.withValues(alpha: 0.65)),
        child: build(context),
      ),
    ),
  );
  final phone = AntTheme.of(context).isMobile;
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      motion: const RawMotion.timed(
        duration: antSlow,
        curve: Curves.ease,
        reverseCurve: FlippedCurve(Curves.ease),
        exact: true,
      ),
      spacing: 16,
      paddingOf: (context, size) => phone
          ? EdgeInsets.zero
          : EdgeInsets.symmetric(
              horizontal: images.length > 1 ? 66 : 0,
              vertical: math.max(size.height * 0.15, 66),
            ),
      loadingBuilder: (context, progress) => own((context) => const AntSpin()),
      errorBuilder: (context, retry) => own((context) => _Failed(retry: retry)),
      layoutBuilder: (context, details, pictures) => own(
        (context) => _Viewer(
          details: details,
          pictures: pictures,
          actionsBuilder: actionsBuilder,
        ),
      ),
    ),
  );
}

class _Viewer extends StatelessWidget {
  const _Viewer({
    required this.details,
    required this.pictures,
    required this.actionsBuilder,
  });

  final RawImageViewerDetails details;
  final Widget pictures;
  final List<Widget> Function(BuildContext context, int index)? actionsBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final phone = theme.isMobile;
    final words = RawWidgetsLocalizations.of(context);
    final many = details.count > 1;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final own = actionsBuilder?.call(context, details.index) ?? const [];
    final title = details.image.title;
    final caption = details.image.caption;
    // The picture says these to a screen reader.
    final named = [
      if (title != null)
        ExcludeSemantics(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFEEEEEE)),
          ),
        ),
      if (caption != null)
        ExcludeSemantics(child: Text(caption, textAlign: TextAlign.center)),
    ];
    // The buttons come in as the viewer opens, and go when they are not wanted.
    Widget shown(Widget child) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: AnimatedOpacity(
          opacity: details.showsControls ? 1 : 0,
          duration: rawReduceMotionOf(context) ? Duration.zero : antMid,
          child: child,
        ),
      ),
    );
    final place = Text(
      '${words.formatDecimal(details.index + 1)} / '
      '${words.formatDecimal(details.count)}',
      style: phone
          ? theme.textTheme.large.copyWith(color: const Color(0xFFEEEEEE))
          : null,
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: ColoredBox(
            color: phone ? const Color(0xBF000000) : theme.colors.mask,
          ),
        ),
        pictures,
        if (phone && many)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Center(child: shown(ExcludeSemantics(child: place))),
              ),
            ),
          ),
        if (!phone && many) ...[
          PositionedDirectional(
            start: 12,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                _Round(
                  icon: ltr ? AntIcons.leftOutlined : AntIcons.rightOutlined,
                  label: words.previousImageTooltip,
                  onPressed: details.previous,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: 12,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                _Round(
                  icon: ltr ? AntIcons.rightOutlined : AntIcons.leftOutlined,
                  label: words.nextImageTooltip,
                  onPressed: details.next,
                ),
              ),
            ),
          ),
        ],
        // A finger pulls a picture away; a reader who hears the screen has the
        // cross on a phone too.
        PositionedDirectional(
          top: 12,
          end: 12,
          child: SafeArea(
            child: shown(
              _Round(
                icon: AntIcons.closeOutlined,
                label: words.closeButtonLabel,
                onPressed: details.close,
              ),
            ),
          ),
        ),
        if (!phone || own.isNotEmpty || named.isNotEmpty)
          Positioned(
            left: 16,
            right: 16,
            bottom: 32,
            child: SafeArea(
              top: false,
              child: shown(
                Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: theme.metrics.base,
                  children: [
                    if (named.isNotEmpty)
                      Column(mainAxisSize: MainAxisSize.min, children: named),
                    if (!phone && many) ExcludeSemantics(child: place),
                    if (!phone || own.isNotEmpty)
                      DecoratedBox(
                        decoration: ShapeDecoration(
                          color: const Color(0x1A000000),
                          shape: switch (theme.corners.fullMaxRadius) {
                            final most? => RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(most),
                            ),
                            null => const StadiumBorder(),
                          },
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: theme.metrics.lg,
                          ),
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 12,
                            children: [
                              ...own,
                              if (!phone) ...[
                                AntViewerAction(
                                  icon: const AntIcon(AntIcons.zoomOutOutlined),
                                  semanticLabel: words.zoomOutTooltip,
                                  onPressed: details.zoomOut,
                                ),
                                AntViewerAction(
                                  icon: const AntIcon(AntIcons.zoomInOutlined),
                                  semanticLabel: words.zoomInTooltip,
                                  onPressed: details.zoomIn,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A button in the bar at the foot of [showAntImageViewer].
///
/// {@category Display}
class AntViewerAction extends StatelessWidget {
  /// A button that shows [icon].
  const AntViewerAction({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
  });

  /// Its icon.
  final Widget icon;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => _button(
    semanticLabel,
    onPressed,
    (part) => (
      const Color(0x00000000),
      _white.withValues(
        alpha: part.isDisabled
            ? 0.25
            : part.isHovered || part.isPressed
            ? 0.85
            : 0.65,
      ),
    ),
    icon,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed));
  }
}

class _Round extends StatelessWidget {
  const _Round({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final AntIconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => _button(
    label,
    onPressed,
    (part) => (
      Color.fromRGBO(
        0,
        0,
        0,
        part.isDisabled
            ? 0
            : part.isHovered && !part.isPressed
            ? 0.2
            : 0.1,
      ),
      _white.withValues(alpha: part.isDisabled ? 0.25 : null),
    ),
    AntIcon(icon),
  );
}

// A round one, 42 wide, with the ground and the ink [look] says.
Widget _button(
  String label,
  VoidCallback? press,
  (Color, Color) Function(AntPart part) look,
  Widget icon,
) => RawButton(
  onPressed: press,
  semanticLabel: label,
  excludeSemantics: true,
  mouseCursor: press == null
      ? SystemMouseCursors.forbidden
      : SystemMouseCursors.click,
  builder: (context, states, _) {
    final part = AntPart(context, const [], states);
    final (fill, ink) = look(part);
    return AntPressable(
      child: part.surface(
        AntFace(fill: fill, radius: part.roundEnd),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: IconTheme.merge(
            data: IconThemeData(color: ink, size: 18),
            child: icon,
          ),
        ),
      ),
    );
  },
);

// What stands in the place of a picture that did not load.
class _Failed extends StatelessWidget {
  const _Failed({required this.retry});

  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        Text(words.imageErrorLabel, textAlign: TextAlign.center),
        AntButton(onPressed: retry, child: Text(words.retryButtonLabel)),
      ],
    );
  }
}
