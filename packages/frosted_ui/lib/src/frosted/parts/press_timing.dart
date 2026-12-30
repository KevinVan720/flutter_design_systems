import '../theme.dart';

/// How long the change takes when a control is pressed or let go: a press shows
/// almost at once, and the way back is slower. For Frosted's own components.
Duration frostedPressTiming(FrostedMotion motion, {required bool pressed}) =>
    pressed ? motion.fast ~/ 2 : motion.base;
