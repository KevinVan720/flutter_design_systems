import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawBoxDecoration;

import '../../parts/relief.dart';
import '../../icons.dart';
import '../../theme.dart';
import '../../styled.dart';

/// How a picture fills its box.
enum Fluent2ImageFit {
  /// Stretched to the box.
  fill,

  /// At its own size in the top start corner, cropped.
  none,

  /// At its own size in the middle, cropped.
  center,

  /// The whole picture, as large as fits.
  contain,

  /// Fills the box, cropped; the default.
  cover,
}

/// The shape of a [Fluent2Image].
enum Fluent2ImageShape {
  /// Square corners, the default.
  square,

  /// Rounded corners.
  rounded,

  /// A circle.
  circular,
}

/// A picture with a placeholder while it loads or when it can't be loaded.
///
/// Without a [semanticLabel] a screen reader skips it.
///
/// ```dart
/// Fluent2Image(image: photo, width: 160, aspectRatio: 4 / 3, shape: Fluent2ImageShape.rounded, fit: Fluent2ImageFit.cover, semanticLabel: 'The team at the offsite')
/// ```
class Fluent2Image extends StatelessWidget {
  /// A picture of [image].
  const Fluent2Image({
    this.image,
    this.width,
    this.height,
    this.aspectRatio,
    this.fit = Fluent2ImageFit.cover,
    this.shape = Fluent2ImageShape.square,
    this.bordered = false,
    this.shadow = false,
    this.block = false,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The picture; null shows the placeholder.
  final ImageProvider? image;

  /// The width.
  final double? width;

  /// The height.
  final double? height;

  /// The width divided by the height, when only one of them is given.
  final double? aspectRatio;

  /// How the picture fills the box.
  final Fluent2ImageFit fit;

  /// The shape.
  final Fluent2ImageShape shape;

  /// Whether it has a border.
  final bool bordered;

  /// Whether it has a shadow.
  final bool shadow;

  /// Whether it is as wide as its parent.
  final bool block;

  /// What the picture shows, for a screen reader.
  final String? semanticLabel;

  /// Its style, over [Fluent2ComponentThemes.image], around the whole component; see [Fluent2Styled].
  ///
  /// Also uses `depth` and `shadows`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.image],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final image = this.image;
    final ratio = aspectRatio;
    const placeholder = _Placeholder();
    Widget picture = image == null
        ? placeholder
        : Image(
            image: image,
            fit: switch (fit) {
              Fluent2ImageFit.fill => BoxFit.fill,
              Fluent2ImageFit.none => BoxFit.none,
              Fluent2ImageFit.center => BoxFit.none,
              Fluent2ImageFit.contain => BoxFit.contain,
              Fluent2ImageFit.cover => BoxFit.cover,
            },
            alignment: fit == Fluent2ImageFit.none
                ? AlignmentDirectional.topStart
                : Alignment.center,
            width: double.infinity,
            height: double.infinity,
            excludeFromSemantics: true,
            gaplessPlayback: true,
            frameBuilder: (context, child, frame, sync) =>
                sync || frame != null ? child : placeholder,
            errorBuilder: (context, error, stack) => placeholder,
          );
    final BorderRadius? radius = switch (shape) {
      Fluent2ImageShape.square => null,
      Fluent2ImageShape.rounded => BorderRadius.circular(t.radiusMedium),
      Fluent2ImageShape.circular => null,
    };
    final circle = shape == Fluent2ImageShape.circular;
    picture = circle
        ? ClipOval(child: picture)
        : radius != null
        ? ClipRRect(borderRadius: radius, child: picture)
        : ClipRect(child: picture);
    picture = DecoratedBox(
      decoration: RawBoxDecoration(
        borderRadius: radius,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        boxShadow: fluent2Shadows(
          Fluent2StyleOf([style, t.components.image], const {}),
          shadow ? t.shadows.shadow4 : null,
        ),
      ),
      position: DecorationPosition.background,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: radius,
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          border: bordered ? Border.all(color: t.colors.neutralStroke1) : null,
        ),
        child: picture,
      ),
    );
    Widget sized = SizedBox(
      width: block ? double.infinity : width,
      height: height,
      child: picture,
    );
    if (ratio != null && (height == null || (width == null && !block))) {
      sized = SizedBox(
        width: block ? double.infinity : width,
        child: AspectRatio(aspectRatio: ratio, child: picture),
      );
    }
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: sized)
        : Semantics(image: true, label: label, child: sized);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(DoubleProperty('aspectRatio', aspectRatio, defaultValue: null))
      ..add(
        EnumProperty<Fluent2ImageFit>(
          'fit',
          fit,
          defaultValue: Fluent2ImageFit.cover,
        ),
      )
      ..add(
        EnumProperty<Fluent2ImageShape>(
          'shape',
          shape,
          defaultValue: Fluent2ImageShape.square,
        ),
      )
      ..add(FlagProperty('bordered', value: bordered, ifTrue: 'bordered'))
      ..add(FlagProperty('shadow', value: shadow, ifTrue: 'shadow'))
      ..add(FlagProperty('block', value: block, ifTrue: 'block'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    return ColoredBox(
      color: t.surfaceAlt,
      child: LayoutBuilder(
        builder: (context, box) {
          if (!box.hasBoundedWidth || !box.hasBoundedHeight) {
            return const SizedBox.shrink();
          }
          final side = box.biggest.shortestSide;
          if (side < 28) return const SizedBox.expand();
          final glyph = side >= 96 ? Fluent2IconSize.i32 : Fluent2IconSize.i20;
          return Center(
            child: Icon(Fluent2Icons.image, size: glyph, color: t.textQuiet),
          );
        },
      ),
    );
  }
}
