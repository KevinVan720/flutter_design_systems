import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'well.dart';

/// A field to choose files, with the chosen ones below.
///
/// Your app opens the files in [onPressed]. For dropped files it needs a
/// plugin; set [dragging] while they are over the field.
///
/// ```dart
/// WeFileUpload(
///   labelText: 'Receipts',
///   message: 'Photos or PDF, 10 MB at most',
///   buttonLabel: 'Choose files',
///   files: [for (final file in files) file.name],
///   onPressed: choose,
///   onRemoved: (index) => setState(() => files.removeAt(index)),
/// )
/// ```
///
/// {@category Inputs}
class WeFileUpload extends StatelessWidget {
  /// A field with a button called [buttonLabel].
  const WeFileUpload({
    super.key,
    required this.onPressed,
    required this.buttonLabel,
    this.files = const [],
    this.onRemoved,
    this.labelText,
    this.message,
    this.helperText,
    this.errorText,
    this.required = false,
    this.dragging = false,
    this.style,
  });

  /// Called when the button is pressed, to open a file picker; null disables
  /// it.
  final VoidCallback? onPressed;

  /// The label of the button.
  final String buttonLabel;

  /// The names of the chosen files.
  final List<String> files;

  /// Called with the index of a file whose delete button is pressed; null shows
  /// no such button.
  final ValueChanged<int>? onRemoved;

  /// The label.
  final String? labelText;

  /// A text below the label of the button.
  final String? message;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// Whether files are being dragged over it.
  final bool dragging;

  /// Its style, over [WeThemeData.fileUploadStyle].
  ///
  /// Uses only `backgroundColor`, the border, `borderRadius`, `shadows`,
  /// `padding`, `minimumSize` and `textStyle`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
    final layers = [style, theme.fileUploadStyle];
    final enabled = onPressed != null;
    final c = theme.colors;
    final remove = RawWidgetsLocalizations.of(context).deleteButtonTooltip;
    return weField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: labelText,
        child: WeWell(
          layers: layers,
          enabled: enabled,
          isError: errorText != null,
          active: dragging && enabled,
          nameOver: true,
          padding: const EdgeInsetsDirectional.fromSTEB(
            weSide,
            weSide,
            0,
            weSide,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RawButton(
                onPressed: onPressed,
                semanticLabel: [buttonLabel, ?message].join(', '),
                excludeSemantics: true,
                builder: (context, states, _) => _add(
                  WePart(context, layers, {
                    ...states,
                    if (dragging && enabled) WidgetState.pressed,
                  }),
                ),
              ),
              for (final (index, name) in files.indexed) ...[
                if (index == 0)
                  const SizedBox(height: 12)
                else
                  const WeHairline(),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            name,
                            style: theme.textTheme.body.copyWith(
                              color: enabled ? c.ink : c.inkOff,
                            ),
                          ),
                        ),
                      ),
                      if (onRemoved case final taken?) ...[
                        const SizedBox(width: 8),
                        WeFieldButton(
                          icon: const WeIcon(WeIcons.close),
                          semanticLabel: '$remove $name',
                          onPressed: () => taken(index),
                        ),
                        SizedBox(width: weKeySide(context)),
                      ] else
                        const SizedBox(width: weSide),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // WeUI's square for one more picture, with the words beside it.
  Widget _add(WePart part) {
    final c = part.colors;
    return WePressable(
      child: Row(
        children: [
          Opacity(
            opacity: part.isDisabled ? weOffShare : 1,
            child: WeSurface(
              face: WeFace(
                fill: c.isDark
                    ? const Color(0xFF2E2E2E)
                    : const Color(0xFFEDEDED),
                veil: part.veil,
                radius: 0,
                focus: part.isFocused,
              ),
              child: SizedBox.square(
                dimension: 96,
                child: CustomPaint(
                  painter: _CrossPainter(
                    c.isDark
                        ? const Color(0xFF6D6D6D)
                        : const Color(0xFFA3A3A3),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(buttonLabel, style: part.text(part.type.body, c.ink)),
                if (message case final words?)
                  Text(
                    words,
                    style: part.type.secondary.copyWith(
                      color: part.isDisabled ? c.inkOff : c.inkMuted,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: weSide),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(IntProperty('files', files.length))
      ..add(FlagProperty('dragging', value: dragging, ifTrue: 'file over it'))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

// The cross of the square: a third of its side, 2 thick.
class _CrossPainter extends CustomPainter {
  const _CrossPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    final paint = Paint()..color = color;
    canvas
      ..drawRect(Rect.fromCenter(center: middle, width: 32, height: 2), paint)
      ..drawRect(Rect.fromCenter(center: middle, width: 2, height: 32), paint);
  }

  @override
  bool shouldRepaint(_CrossPainter old) => old.color != color;
}
