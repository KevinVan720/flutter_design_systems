// A picture from an ImageProvider, with a stand-in until it loads.
import 'package:flutter/widgets.dart';

/// [image], with [placeholder] while it loads and when it can't be loaded. A
/// screen reader skips it.
Widget comicPicture(
  ImageProvider image, {
  required Widget placeholder,
  BoxFit fit = BoxFit.cover,
}) => Image(
  image: image,
  fit: fit,
  excludeFromSemantics: true,
  gaplessPlayback: true,
  frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
      wasSynchronouslyLoaded || frame != null ? child : placeholder,
  errorBuilder: (context, error, stackTrace) => placeholder,
);
