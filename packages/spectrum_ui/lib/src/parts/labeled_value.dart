import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/scale.dart';
import 'common.dart';
import 'field.dart';

/// A label with a value to read, such as the date of an invoice.
///
/// It looks like a field, and in a [SpectrumForm] its label is where those of
/// the fields are.
///
/// ```dart
/// const SpectrumLabeledValue(
///   labelText: 'Client',
///   child: Text('City museum'),
/// )
/// ```
///
/// {@category Data}
class SpectrumLabeledValue extends StatelessWidget {
  /// The value [child] with [labelText].
  const SpectrumLabeledValue({
    super.key,
    required this.labelText,
    required this.child,
    this.size,
  });

  /// The label.
  final String labelText;

  /// The value.
  final Widget child;

  /// The size of the text; when null, that of its form, or medium without one.
  final SpectrumSize? size;

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, size);
    final part = SpectrumPart(context, const [], const {}, size: own);
    return MergeSemantics(
      child: spectrumField(
        size: own,
        labelText: labelText,
        child: DefaultTextStyle(
          style: part.words.copyWith(color: part.colors.body),
          child: child,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null));
  }
}
