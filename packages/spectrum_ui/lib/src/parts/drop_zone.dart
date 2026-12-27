import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/palette.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A place in dashes where files are dropped.
///
/// What drops the files is the app's (a plugin): it says through [isDropTarget]
/// that some are held over it. A button inside opens the files for everyone who
/// does not drag.
///
/// ```dart
/// SpectrumDropZone(
///   isDropTarget: dragging,
///   child: SpectrumIllustratedMessage(
///     illustration: const SpectrumIllustration(SpectrumIllustrations.cloudUpload),
///     title: const Text('Drop your receipts'),
///     actions: [
///       SpectrumButton(onPressed: browse, child: const Text('Choose files')),
///     ],
///   ),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumDropZone extends StatelessWidget {
  /// A place round [child].
  const SpectrumDropZone({
    super.key,
    required this.child,
    this.isDropTarget = false,
    this.replaceMessage,
    this.semanticLabel,
    this.style,
  });

  /// What is in it: usually a `SpectrumIllustratedMessage`.
  final Widget child;

  /// Whether files are held over it.
  final bool isDropTarget;

  /// Words over [child] while files are held over it, where they would take the
  /// place of what is there.
  final String? replaceMessage;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its look over [SpectrumThemeData.dropZoneStyle]: the ground, the dashes,
  /// the corner and the padding.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(
      context,
      [style, SpectrumTheme.of(context).dropZoneStyle],
      {if (isDropTarget) WidgetState.hovered},
    );
    final c = part.colors;
    final blue = c.palette[SpectrumHue.blue];
    final corners =
        part.look.borderRadius?.resolve(part.direction) ??
        BorderRadius.circular(part.corners.card);
    final line =
        part.look.sideColor ?? (isDropTarget ? blue[800] : c.gray[300]);
    final edge = RoundedRectangleBorder(
      borderRadius: corners,
      side: BorderSide(color: line, width: 2),
    );
    final words = replaceMessage;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color:
              part.look.backgroundColor ??
              blue[200].withValues(alpha: isDropTarget ? null : 0),
          shape: isDropTarget
              ? edge
              : RawDashedBorder(border: edge, dashes: const [6, 4]),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: part.padding(const EdgeInsets.all(26)),
              child: Center(
                heightFactor: 1,
                child: isDropTarget
                    ? IconTheme.merge(
                        data: IconThemeData(color: c.fill(c.accent)),
                        child: child,
                      )
                    : child,
              ),
            ),
            if (isDropTarget && words != null)
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: part.px(192)),
                child: SpectrumSurface(
                  face: SpectrumFace(
                    fill: c.fill(c.accent),
                    radius: part.corners.control,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Text(
                      words,
                      textAlign: TextAlign.center,
                      style: spectrumWeight(
                        part.words,
                        700,
                      ).copyWith(color: const Color(0xFFFFFFFF)),
                    ),
                  ),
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
    properties
      ..add(
        FlagProperty(
          'isDropTarget',
          value: isDropTarget,
          ifTrue: 'isDropTarget',
        ),
      )
      ..add(
        StringProperty('replaceMessage', replaceMessage, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
