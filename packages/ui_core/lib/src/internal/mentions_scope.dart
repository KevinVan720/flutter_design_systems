// What a text field and the mentions round it know of each other. Inside
// ui_core; not exported.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A text field with mentions round it. Not exported.
abstract interface class MentionsField {
  /// The controller of the field.
  TextEditingController get controller;

  /// The focus node of the field.
  FocusNode get focusNode;

  /// The state of the field's text; null before it is built.
  EditableTextState? get editableText;

  /// Whether the user can change the text.
  bool get isEditable;
}

/// The mentions round a text field. Not exported.
abstract interface class MentionsHost {
  /// Adds [field], or updates it when its controller or focus node has changed.
  void attach(MentionsField field);

  /// Removes [field].
  void detach(MentionsField field);

  /// Whether the list is open.
  bool get isOpen;

  /// Hears that a press on a field has begun, before anything beside it does.
  void pressed();

  /// Handles a key before the field does.
  KeyEventResult onKeyEvent(KeyEvent event);

  /// Puts the decorations of the mentions behind the [text] of [field].
  Widget behind(MentionsField field, Widget text);
}

/// Tells the text fields below it about the mentions round them.
class MentionsScope extends InheritedWidget {
  /// Gives [host] to the fields in [child].
  const MentionsScope({
    super.key,
    required this.host,
    required this.styleOf,
    required super.child,
  });

  /// The mentions.
  final MentionsHost host;

  /// The text style of a `RawMention`; null for none.
  final TextStyle? Function(Object mention) styleOf;

  /// The scope round [context], which then rebuilds when the scope changes.
  static MentionsScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MentionsScope>();

  /// The scope round [context], without a rebuild when the scope changes.
  static MentionsScope? read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<MentionsScope>();

  // The looks give closures: every build may paint the pieces another way.
  @override
  bool updateShouldNotify(MentionsScope oldWidget) => true;
}

/// Draws the decorations of the mentions behind the text field in [child].
class PiecesBehind extends SingleChildRenderObjectWidget {
  /// Draws [decorationOf] behind each of [pieces].
  const PiecesBehind({
    super.key,
    required this.controller,
    required this.pieces,
    required this.decorationOf,
    required this.padding,
    required super.child,
  });

  /// The controller of the field, which tells when to draw again.
  final Listenable controller;

  /// The mentions and where they are in the text.
  final List<(TextRange, Object)> Function() pieces;

  /// The decoration behind a mention; null for none.
  final Decoration? Function(Object mention) decorationOf;

  /// The space between a mention and the edge of its decoration.
  final EdgeInsets padding;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPiecesBehind(this, createLocalImageConfiguration(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderPiecesBehind).update(
        this,
        createLocalImageConfiguration(context),
      );
}

// The least space between what stands behind two pieces side by side.
const double _gap = 2;

class _RenderPiecesBehind extends RenderProxyBox {
  _RenderPiecesBehind(this._widget, this._images);

  PiecesBehind _widget;
  ImageConfiguration _images;
  final Map<Decoration, BoxPainter> _painters = {};
  // The text's scrolling, heard while it is drawn.
  ViewportOffset? _offset;

  void update(PiecesBehind widget, ImageConfiguration images) {
    if (attached && !identical(widget.controller, _widget.controller)) {
      _widget.controller.removeListener(markNeedsPaint);
      widget.controller.addListener(markNeedsPaint);
    }
    _widget = widget;
    _images = images;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _widget.controller.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _widget.controller.removeListener(markNeedsPaint);
    _hear(null);
    _forgetPainters();
    super.detach();
  }

  @override
  void dispose() {
    _forgetPainters();
    super.dispose();
  }

  void _forgetPainters() {
    for (final painter in _painters.values) {
      painter.dispose();
    }
    _painters.clear();
  }

  void _hear(ViewportOffset? offset) {
    if (identical(offset, _offset)) return;
    _offset?.removeListener(markNeedsPaint);
    _offset = offset?..addListener(markNeedsPaint);
  }

  static RenderEditable? _editableIn(RenderObject? object) {
    if (object is RenderEditable) return object;
    RenderEditable? found;
    object?.visitChildren((child) => found ??= _editableIn(child));
    return found;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final editable = _editableIn(child);
    final pieces = _widget.pieces();
    _hear(pieces.isEmpty ? null : editable?.offset);
    if (editable != null && pieces.isNotEmpty) {
      _paintPieces(context.canvas, offset, editable, pieces);
    }
    super.paint(context, offset);
  }

  void _paintPieces(
    Canvas canvas,
    Offset offset,
    RenderEditable editable,
    List<(TextRange, Object)> pieces,
  ) {
    final toThis = editable.getTransformTo(this);
    // Scrolled out of the field, a piece is not seen.
    final seen = _widget.padding
        .inflateRect(MatrixUtils.transformRect(toThis, editable.paintBounds))
        .shift(offset);
    final length = editable.plainText.length;
    canvas
      ..save()
      ..clipRect(seen);
    final behind = <(Decoration, Rect)>[];
    for (final (range, mention) in pieces) {
      final decoration = _widget.decorationOf(mention);
      if (decoration == null || range.end > length) continue;
      for (final (i, line) in _lines(editable, range).indexed) {
        var rect = _widget.padding
            .inflateRect(MatrixUtils.transformRect(toThis, line))
            .shift(offset);
        if (i == 0 && behind.isNotEmpty) {
          final (before, last) = behind.last;
          final (first, second) = _apart(last, rect);
          behind.last = (before, first);
          rect = second;
        }
        behind.add((decoration, rect));
      }
    }
    for (final (decoration, rect) in behind) {
      final painter = _painters[decoration] ??= decoration.createBoxPainter(
        markNeedsPaint,
      );
      painter.paint(canvas, rect.topLeft, _images.copyWith(size: rect.size));
    }
    canvas.restore();
  }

  // Two pieces side by side, moved apart where they would touch.
  static (Rect, Rect) _apart(Rect a, Rect b) {
    if (b.center.dy < a.top || b.center.dy > a.bottom) return (a, b);
    final leftToRight = a.center.dx < b.center.dx;
    final (left, right) = leftToRight ? (a, b) : (b, a);
    final less = (_gap - (right.left - left.right)) / 2;
    if (less <= 0) return (a, b);
    final (l, r) = (
      Rect.fromLTRB(left.left, left.top, left.right - less, left.bottom),
      Rect.fromLTRB(right.left + less, right.top, right.right, right.bottom),
    );
    return leftToRight ? (l, r) : (r, l);
  }

  // The boxes of a word. A selection's may run on to the end of the longest
  // line, as the field's platform draws it: these end where the word does.
  static Iterable<Rect> _boxes(
    RenderEditable editable,
    int start,
    int end,
  ) sync* {
    final caret = editable
        .getLocalRectForCaret(
          TextPosition(offset: end, affinity: TextAffinity.upstream),
        )
        .shift(-editable.cursorOffset);
    for (final box in editable.getBoxesForSelection(
      TextSelection(baseOffset: start, extentOffset: end),
    )) {
      final rect = box.toRect();
      final ltr = box.direction == TextDirection.ltr;
      final past = ltr ? rect.right - caret.left : caret.right - rect.left;
      // A caret stands on whole pixels: less than one is no difference.
      final runsOn =
          past > 1 &&
          rect.top < caret.center.dy &&
          caret.center.dy < rect.bottom;
      if (!runsOn) {
        yield rect;
      } else if (past < rect.width) {
        yield ltr
            ? Rect.fromLTRB(rect.left, rect.top, caret.left, rect.bottom)
            : Rect.fromLTRB(caret.right, rect.top, rect.right, rect.bottom);
      }
    }
  }

  // A box for each line [range] stands on, without the space at a line's end.
  static List<Rect> _lines(RenderEditable editable, TextRange range) {
    final lines = <Rect>[];
    final words = RegExp(r'\S+')
        .allMatches(range.textInside(editable.plainText));
    for (final rect in [
      for (final word in words)
        ..._boxes(editable, range.start + word.start, range.start + word.end),
    ]) {
      if (lines.isNotEmpty &&
          lines.last.center.dy > rect.top &&
          lines.last.center.dy < rect.bottom) {
        lines.last = lines.last.expandToInclude(rect);
      } else {
        lines.add(rect);
      }
    }
    return lines;
  }
}
