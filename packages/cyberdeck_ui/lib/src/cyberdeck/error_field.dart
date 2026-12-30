import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'message_under.dart';
import 'text_field.dart' show CyberdeckFieldMessage;

/// [child] with [errorText] below it, for a component that isn't a text field.
/// The component keeps its size, its place and the keyboard focus when an error
/// comes or goes.
Widget cyberdeckErrorField({
  required Widget child,
  required String? errorText,
  bool enabled = true,
  bool? mergeSemantics,
}) => RawInputDecorator(
  errorText: errorText,
  isError: errorText != null,
  enabled: enabled,
  mergeSemantics: mergeSemantics,
  builder: (context, parts) => MessageUnder(
    control: parts.control,
    // The field says its error; the drawn line is silent.
    message: parts.errorText == null
        ? null
        : ExcludeSemantics(
            child: CyberdeckFieldMessage(errorText: parts.errorText),
          ),
  ),
  child: child,
);
