import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/scale.dart';
import 'common.dart';
import 'field.dart';

/// Something's name and its value, to read: a project's client, an invoice's
/// date.
///
/// It looks as a field does, so that a page reads the same before and after it
/// is edited. Under one another in a `SpectrumForm` the names can stand beside
/// the values.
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
  /// The value [child], called [labelText].
  const SpectrumLabeledValue({
    super.key,
    required this.labelText,
    required this.child,
    this.size,
  });

  /// The name.
  final String labelText;

  /// The value.
  final Widget child;

  /// How large the words are; its form's size when null, and medium outside
  /// one.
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
