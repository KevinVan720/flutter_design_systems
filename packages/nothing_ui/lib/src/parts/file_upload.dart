import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'field.dart';
import 'well.dart';

/// A place for files: a button that opens the system's own chooser, and the
/// files chosen under it.
///
/// It shows what an app hands it. For files dragged in from another window,
/// put the drop area of a plugin round it and set [dragging] while one is held
/// over it.
///
/// ```dart
/// NothingFileUpload(
///   labelText: 'Receipts',
///   message: 'Drop files here, or',
///   buttonLabel: 'Choose files',
///   files: [for (final file in files) file.name],
///   onPressed: choose,
///   onRemoved: (index) => setState(() => files.removeAt(index)),
/// )
/// ```
///
/// {@category Inputs}
class NothingFileUpload extends StatelessWidget {
  /// A place for files with a button that reads [buttonLabel].
  const NothingFileUpload({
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

  /// Opens the chooser; null turns it off.
  final VoidCallback? onPressed;

  /// The button's words.
  final String buttonLabel;

  /// The names of the files chosen.
  final List<String> files;

  /// Called with the place of a file whose cross is pressed; null: they stay.
  final ValueChanged<int>? onRemoved;

  /// The label above it.
  final String? labelText;

  /// Words before the button.
  final String? message;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// Whether a file is held over it.
  final bool dragging;

  /// Its look over [NothingThemeData.fileUploadStyle]: the box, its edge, the corner and the padding.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = NothingTheme.of(context);
    final layers = [style, theme.fileUploadStyle];
    final enabled = onPressed != null;
    final c = theme.colors;
    final quiet = enabled ? c.inkMuted : c.inkOff;
    final remove = RawWidgetsLocalizations.of(context).deleteButtonTooltip;
    return nothingField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: labelText,
        child: NothingWell(
          layers: layers,
          enabled: enabled,
          isError: errorText != null,
          active: dragging && enabled,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  NothingIcon(NothingIcons.upload, size: 24, color: quiet),
                  if (message case final words?)
                    Text(
                      words,
                      style: theme.textTheme.body.copyWith(color: quiet),
                    ),
                  NothingButton(onPressed: onPressed, child: Text(buttonLabel)),
                ],
              ),
              for (final (index, name) in files.indexed) ...[
                if (index == 0)
                  const SizedBox(height: 12)
                else
                  SizedBox(height: 1, child: ColoredBox(color: c.line)),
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
                        NothingFieldButton(
                          icon: const NothingIcon(NothingIcons.close),
                          semanticLabel: '$remove $name',
                          onPressed: () => taken(index),
                        ),
                      ],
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(IntProperty('files', files.length))
      ..add(FlagProperty('dragging', value: dragging, ifTrue: 'file over it'))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
