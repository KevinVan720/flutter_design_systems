part of '../checks.dart';

/// Finds the help or the error of a field that a screen reader doesn't read
/// together with the field, reads twice, or doesn't read at all.
///
/// Give it the texts on the screen as [words]. A [RawInputDecorator] with
/// `helperText` and `errorText` reads them with the field; put the text you
/// draw in an [ExcludeSemantics]. A copy in a live region, which announces an
/// error, isn't reported.
///
/// ```dart
/// const DesignFieldWordsCheck(
///   label: 'Mine',
///   words: ['We never share it', 'Enter a valid email'],
/// ).check(tester.element(find.byType(SignUpForm))).verify();
/// ```
@immutable
class DesignFieldWordsCheck implements DesignCheck {
  /// Creates the check.
  const DesignFieldWordsCheck({
    String? label,
    @Deprecated(_renamedToLabel) String? look,
    required this.words,
  }) : label = label ?? look ?? '';

  /// The name of what is checked, for the messages.
  final String label;

  /// The old name of [label].
  @Deprecated(_renamedToLabel)
  String get look => label;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) async =>
      check(_testedContext(tester, at));

  /// The help and error texts on the screen.
  final List<String> words;

  /// Looks for [words] on the whole screen of [context]. Throws a [StateError]
  /// if semantics are off.
  DesignReport check(BuildContext context) {
    final root = context.findRenderObject();
    if (root == null || root is! RenderBox || !root.hasSize) {
      return DesignReport(label, const []);
    }
    final semantics = root.owner?.semanticsOwner?.rootSemanticsNode;
    if (semantics == null || !SemanticsBinding.instance.semanticsEnabled) {
      throw StateError(
        'DesignFieldWordsCheck reads the semantics tree: turn semantics on '
        '(a widget test has them unless semanticsEnabled is false; '
        'tester.ensureSemantics() turns them on).',
      );
    }
    final placed = _placedNodes(semantics, View.of(context).devicePixelRatio);
    final rects = {for (final (node, rect) in placed) node: rect};
    final decorated = _decoratedFields(context);
    _DecoratedField? decoratorOf(SemanticsNode node) {
      final rect = rects[node];
      for (final field in decorated) {
        if (field.holds(node, rect)) return field;
      }
      return null;
    }

    final fields = [
      for (final (node, rect) in placed)
        if (!node.isMergedIntoParent &&
            node.getSemanticsData().flagsCollection.isTextField)
          (node, rect),
    ];
    // Read with a field: on a text field's node or inside it, or on the node
    // a RawInputDecorator says its field's words on (its name, or the help
    // and error as its hint: a date field's, a group's) or inside that.
    bool inField(SemanticsNode node, String word) {
      for (SemanticsNode? n = node; n != null; n = n.parent) {
        final d = n.getSemanticsData();
        if (d.flagsCollection.isTextField) return true;
        final field = decoratorOf(n);
        if (field == null) continue;
        final name = field.name;
        if (d.hint.contains(word) ||
            (name != null && name.isNotEmpty && d.label.contains(name))) {
          return true;
        }
      }
      return false;
    }

    final found = <String>[];
    for (final word in words) {
      // Where it is read: on a field, or apart from every field.
      var withField = false;
      (SemanticsNode, Rect)? apart;
      for (final (node, rect) in placed) {
        if (node.isMergedIntoParent) continue;
        final d = node.getSemanticsData();
        final says = [
          d.label,
          d.hint,
          d.value,
          d.tooltip,
        ].any((w) => w.contains(word));
        if (!says) continue;
        if (inField(node, word)) {
          withField = true;
        } else if (apart == null ||
            (_live(apart.$1) && !d.flagsCollection.isLiveRegion)) {
          // A live region beside the field is the error's announcement
          // where the platform takes none; any other copy reads it twice.
          apart = (node, rect);
        }
      }
      final again = apart != null && !_live(apart.$1);
      if (withField && !again) continue;
      if (withField) {
        final rect = apart!.$2;
        found.add(
          'the words "$word" are read on the text field and again on a node '
          'of their own at ${_px(rect.left)}, ${_px(rect.top)}: a screen '
          'reader reads them twice; leave the drawn words out of the tree '
          '(a live region that announces an error is the one copy allowed)',
        );
        continue;
      }
      if (apart == null) {
        found.add('the words "$word" are read nowhere');
        continue;
      }
      final rect = apart.$2;
      // Words a RawInputDecorator's field draws are that field's, whatever
      // text field stands nearer.
      final decorator =
          decoratorOf(apart.$1) ??
          decorated.where((f) => f.draws(word)).firstOrNull;
      final field = decorator != null || fields.isEmpty
          ? null
          : fields.reduce(
              (a, b) =>
                  (b.$2.center - rect.center).distance <
                      (a.$2.center - rect.center).distance
                  ? b
                  : a,
            );
      final name = field?.$1.getSemanticsData().label.split('\n').first;
      final drawnIn = decorator?.name;
      final whose = decorator != null
          ? 'the field${drawnIn == null || drawnIn.isEmpty ? '' : ' "$drawnIn"'} it is drawn in'
          : field == null
          ? 'any text field'
          : 'the text field${name == null || name.isEmpty ? '' : ' "$name"'}';
      found.add(
        'the words "$word" are read on a node of their own at '
        '${_px(rect.left)}, ${_px(rect.top)}, apart from $whose: '
        "a field's help and error are read with it (a RawInputDecorator's "
        'helperText and errorText, the drawn words left out of the tree)',
      );
    }
    return DesignReport(label, found);
  }

  static bool _live(SemanticsNode node) =>
      node.getSemanticsData().flagsCollection.isLiveRegion;
}

// A field a RawInputDecorator builds: its label, its box, and the nodes its
// render objects make, as a debug build maps the render tree to the
// semantics tree (null in a release build: then the nodes in its box).
class _DecoratedField {
  _DecoratedField(this.name, this.box, this.nodes) : rect = _global(box);

  final String? name;
  final RenderBox box;
  final Rect rect;
  final Set<SemanticsNode>? nodes;

  // Whether a paragraph it lays out draws [word].
  bool draws(String word) {
    var found = false;
    void visit(RenderObject r) {
      if (found) return;
      if (r is RenderParagraph &&
          r.text.toPlainText(includeSemanticsLabels: false).contains(word)) {
        found = true;
        return;
      }
      r.visitChildren(visit);
    }

    visit(box);
    return found;
  }

  bool holds(SemanticsNode node, Rect? at) {
    final own = nodes;
    if (own != null) return own.contains(node);
    return at != null && rect.inflate(1).contains(at.center);
  }
}

// The fields RawInputDecorators build under [context].
List<_DecoratedField> _decoratedFields(BuildContext context) {
  final found = <_DecoratedField>[];
  void visit(Element e) {
    final w = e.widget;
    if (w is RawInputDecorator) {
      final box = e.findRenderObject();
      if (box is RenderBox && box.attached && box.hasSize) {
        Set<SemanticsNode>? nodes;
        if (!kReleaseMode) {
          final own = <SemanticsNode>{};
          void read(RenderObject r) {
            final node = r.debugSemantics;
            if (node != null && node.attached) own.add(node);
            r.visitChildren(read);
          }

          read(box);
          nodes = own;
        }
        found.add(_DecoratedField(w.labelText, box, nodes));
      }
    }
    e.visitChildElements(visit);
  }

  if (context is Element) visit(context);
  return found;
}
