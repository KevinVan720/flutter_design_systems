import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Rebuilds the widgets that use a theme when the system's fonts change. Mix it
/// into the [InheritedWidget] of a design system's theme.
///
/// On the web, a font for a language such as Arabic or Japanese can arrive
/// after the first frame. A widget that measures text with a [TextPainter]
/// while it builds would keep the old size without this.
///
/// A render object that keeps its own [TextPainter] needs
/// [RelayoutWhenSystemFontsChangeMixin] as well. It doesn't work with an
/// [InheritedNotifier] or an [InheritedModel].
///
/// ```dart
/// class BrandTheme extends InheritedTheme
///     with RawRebuildWhenSystemFontsChangeMixin {
///   const BrandTheme({super.key, required this.label, required super.child});
///
///   final TextStyle label;
///
///   static BrandTheme of(BuildContext context) =>
///       context.dependOnInheritedWidgetOfExactType<BrandTheme>()!;
///
///   @override
///   Widget wrap(BuildContext context, Widget child) =>
///       BrandTheme(label: label, child: child);
///
///   @override
///   bool updateShouldNotify(BrandTheme oldWidget) => label != oldWidget.label;
/// }
/// ```
///
/// {@category Styles & themes}
mixin RawRebuildWhenSystemFontsChangeMixin on InheritedWidget {
  @override
  InheritedElement createElement() => _SystemFontsElement(this);
}

class _SystemFontsElement extends InheritedElement {
  _SystemFontsElement(super.widget);

  bool _fontsChanged = false;

  void _handleFontsChange() {
    _fontsChanged = true;
    markNeedsBuild();
  }

  @override
  void mount(Element? parent, Object? newSlot) {
    PaintingBinding.instance.systemFonts.addListener(_handleFontsChange);
    super.mount(parent, newSlot);
  }

  @override
  Widget build() {
    if (_fontsChanged) {
      _fontsChanged = false;
      notifyClients(widget as InheritedWidget);
      final child = renderObject;
      if (child != null && !_isUnderAnother) _layOutAgain(child);
    }
    return super.build();
  }

  /// Whether a theme above this one already lays out the child again.
  bool get _isUnderAnother {
    var found = false;
    visitAncestorElements((element) {
      found = element is _SystemFontsElement;
      return !found;
    });
    return found;
  }

  @override
  void unmount() {
    PaintingBinding.instance.systemFonts.removeListener(_handleFontsChange);
    super.unmount();
  }
}

// Text lays out again by itself, but its new size goes no further up than the
// first box it can't change: a row that measures its children, then holds them
// to the tallest, keeps the old height. So all of it lays out and paints again,
// as a hot reload has it do.
void _layOutAgain(RenderObject object) {
  object.markNeedsLayout();
  // A text under an IntrinsicWidth or an IntrinsicHeight: flutter/flutter#195134,
  // fixed by https://github.com/flutter/flutter/pull/195139. It answers how wide
  // and how tall it would be from a second TextPainter, and a change of the
  // fonts leaves that one's layout as it was, so the box round the text keeps
  // the old font's size. That painter lays out again when the text's direction
  // changes: this asks for a width in the other direction and puts the
  // direction back. Text with widgets in it is left as Flutter has it, since
  // asking its widgets for a width throws where one has none to give (a
  // LayoutBuilder).
  //
  // Goes when ui_core's Flutter floor is a stable release with that fix.
  switch (object) {
    case RenderParagraph(firstChild: null, :final textDirection):
      object
        ..textDirection = _other(textDirection)
        ..getMinIntrinsicWidth(double.infinity)
        ..textDirection = textDirection;
    case RenderEditable(firstChild: null, :final textDirection):
      object
        ..textDirection = _other(textDirection)
        ..getMinIntrinsicWidth(double.infinity)
        ..textDirection = textDirection;
  }
  object.visitChildren(_layOutAgain);
}

TextDirection _other(TextDirection direction) => switch (direction) {
  TextDirection.ltr => TextDirection.rtl,
  TextDirection.rtl => TextDirection.ltr,
};
