# Media with fallback: `ExpressiveMedia`

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [`ExpressiveThumbnail`](image-viewer.md) to see a picture large.
- [`ExpressiveAvatar`](avatar.md) for a person.
- [`ExpressiveSkeleton`](skeleton.md) for a whole part of the page that is still loading.

## How it is made

`ExpressiveMedia(…)`

- `ImageProvider<Object>? image`: The picture: an asset, a file, the network or bytes in memory, as Image.image takes it. the placeholder shows while it loads, when it fails, and when this is null.
- `double? aspectRatio`: Sets the ratio of frame width to height.
- `BoxFit fit = BoxFit.cover`: How the picture fills its box.
- `AlignmentGeometry alignment = Alignment.center`: Positions the image inside its frame.
- `ExpressiveCorner corner = ExpressiveCorner.none`: The corner the box is rounded by, on the theme's corner scale.
- `Widget? placeholder`: What shows while the picture is loading or missing.
- `String? semanticLabel`: Describes the picture independently of its fallback.

`ExpressiveMedia.shaped(…)`: A picture masked by the library `shape` (Compose's `Modifier.clip(MaterialShapes.X.toShape())`), square by default. Also takes `required ExpressiveMaterialShape shape`. Without `corner`.

## Its pieces

`ExpressiveCorner`: `none`, `extraSmall`, `small`, `medium`, `large`, `largeIncreased`, `extraLarge`, `extraLargeIncreased`, `extraExtraLarge`, `full`

`ExpressiveMaterialShape`: `circle`, `square`, `slanted`, `arch`, `fan`, `arrow`, `semiCircle`, `oval`, `pill`, `triangle`, `diamond`, `clamShell`, `pentagon`, `gem`, `sunny`, `verySunny`, `cookie4Sided`, `cookie6Sided`, `cookie7Sided`, `cookie9Sided`, `cookie12Sided`, `ghostish`, `clover4Leaf`, `clover8Leaf`, `burst`, `softBurst`, `boom`, `softBoom`, `flower`, `puffy`, `puffyDiamond`, `pixelCircle`, `pixelTriangle`, `bun`, `heart`

Used with it: [`ExpressiveOutlinedButton`](buttons.md), [`ExpressiveSlider`](slider.md).

## Resize a missing cover

A route guide has no cover image. Switch between a wide and a square frame to see how the design system draws its fallback at each size.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ResizeCover extends StatefulWidget {
  const ResizeCover({super.key});
  @override
  State<ResizeCover> createState() => _ResizeCoverState();
}

class _ResizeCoverState extends State<ResizeCover> {
  bool square = false;
  @override
  Widget build(BuildContext context) {
    final aspect = square ? 1.0 : 16 / 9;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 156,
              child: ExpressiveMedia(
                aspectRatio: aspect,
                semanticLabel: 'Route guide cover',
              ),
            ),
            const SizedBox(height: 12),
            ExpressiveOutlinedButton(
              child: Text(square ? 'Wide cover' : 'Square cover'),
              onPressed: () => setState(() => square = !square),
            ),
          ],
        ),
      ),
    );
  }
}
```

## Before and after

Drag across the picture, or use the slider below it, to show more of the original or more of the edit. A double tap goes back to the middle. The example puts two pictures of your own over each other.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class CompareEdit extends StatefulWidget {
  const CompareEdit({super.key});
  @override
  State<CompareEdit> createState() => _CompareEditState();
}

class _CompareEditState extends State<CompareEdit> {
  double before = .5;

  void move(double by) {
    final ltr = Directionality.of(context) == TextDirection.ltr;
    setState(() => before = (before + (ltr ? by : -by)).clamp(0, 1));
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          image: true,
          label: 'Hills in the evening, before and after the edit',
          child: AspectRatio(
            aspectRatio: 2,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                ExpressiveTheme.of(context).shapeScheme.corners.extraLarge,
              ),
              child: LayoutBuilder(
                builder: (context, room) => GestureDetector(
                  onHorizontalDragUpdate: (drag) =>
                      move(drag.delta.dx / room.maxWidth),
                  onDoubleTap: () => setState(() => before = .5),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const CustomPaint(
                        painter: _Hills(Color(0xFFFFC9A3), Color(0xFF8A3B4F)),
                      ),
                      ClipRect(
                        clipper: _Start(before, Directionality.of(context)),
                        child: const CustomPaint(
                          painter: _Hills(Color(0xFFD5D5D5), Color(0xFF6A6A6A)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExpressiveSlider(
          value: before,
          semanticLabel: 'How much of the original to show',
          onChanged: (next) => setState(() => before = next),
        ),
      ],
    ),
  );
}

/// The first [part] of a box, in reading direction.
class _Start extends CustomClipper<Rect> {
  const _Start(this.part, this.direction);

  final double part;
  final TextDirection direction;

  @override
  Rect getClip(Size size) => switch (direction) {
    TextDirection.ltr => Rect.fromLTRB(0, 0, size.width * part, size.height),
    TextDirection.rtl => Rect.fromLTRB(
      size.width * (1 - part),
      0,
      size.width,
      size.height,
    ),
  };

  @override
  bool shouldReclip(_Start old) =>
      old.part != part || old.direction != direction;
}

/// A picture painted in code. An app shows its own: an AssetImage or a
/// NetworkImage.
class _Hills extends CustomPainter {
  const _Hills(this.sky, this.hills);

  final Color sky, hills;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(:width, :height) = size;
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = sky)
      ..drawCircle(
        Offset(width * .7, height * .32),
        height * .1,
        Paint()..color = const Color(0xFFFFFFFF),
      );
    for (final (top, tone) in const [(.56, .4), (.7, .7), (.84, 1.0)]) {
      final hill = Path()
        ..moveTo(0, height * top)
        ..quadraticBezierTo(
          width * .25,
          height * (top - .2),
          width * .5,
          height * top,
        )
        ..quadraticBezierTo(
          width * .8,
          height * (top + .16),
          width,
          height * (top - .08),
        )
        ..lineTo(width, height)
        ..lineTo(0, height);
      canvas.drawPath(hill, Paint()..color = Color.lerp(sky, hills, tone)!);
    }
  }

  @override
  bool shouldRepaint(_Hills old) => old.sky != sky || old.hills != hills;
}
```
