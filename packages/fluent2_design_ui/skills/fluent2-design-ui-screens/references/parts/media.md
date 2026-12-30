# Media with fallback: `Fluent2Image`

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [`Fluent2Thumbnail`](image-viewer.md) to see a picture large.
- [`Fluent2Avatar`](avatar.md) for a person.
- [`Fluent2Skeleton`](skeleton.md) for a whole part of the page that is still loading.

## How it is made

`Fluent2Image(…)`

- `ImageProvider<Object>? image`: Supplies the photo when one is available. The component uses its fallback otherwise.
- `double? width`: Sets the width of the media frame.
- `double? height`: Sets the height of the media frame.
- `double? aspectRatio`: The box's width over its height, where one side is not given.
- `Fluent2ImageFit fit = Fluent2ImageFit.cover`: Controls how the image fits inside its frame.
- `Fluent2ImageShape shape = Fluent2ImageShape.square`: Chooses the outline of the component.
- `bool bordered = false`: Whether a hairline frames it.
- `bool shadow = false`: Whether it is raised with a shadow.
- `bool block = false`: Takes its parent's whole width.
- `String? semanticLabel`: Describes the picture independently of its fallback.

## Its pieces

`Fluent2ImageFit`: `fill`, `none`, `center`, `contain`, `cover`

`Fluent2ImageShape`: `square`, `rounded`, `circular`

Used with it: [`Fluent2Button`](button.md), [`Fluent2Slider`](slider.md).

## Resize a missing cover

A route guide has no cover image. Switch between a wide and a square frame to see how the design system draws its fallback at each size.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
              child: Fluent2Image(
                width: 156,
                height: 156 / aspect,
                semanticLabel: 'Route guide cover',
              ),
            ),
            const SizedBox(height: 12),
            Fluent2Button(
              onPressed: () => setState(() => square = !square),
              child: Text(square ? 'Wide cover' : 'Square cover'),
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
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
                context.fluent2Theme.radiusMedium,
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
        Fluent2Slider(
          value: before,
          max: 1,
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
