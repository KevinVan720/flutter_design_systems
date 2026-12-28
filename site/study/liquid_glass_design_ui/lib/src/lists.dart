part of '../stint_liquid_glass_design.dart';

/// What lies in a list's card from side to side and keeps its own room there.
abstract interface class _Bleeds {}

/// Parts that are rows of a list wherever they stand.
abstract interface class _HasRows {
  List<Widget> rowsIn(BuildContext context);
}

/// A row of a list: a task, a chat, a file, a teammate.
class _Row extends StatelessWidget implements _Bleeds {
  const _Row({
    super.key,
    this.leading,
    required this.title,
    this.titleLines = 2,
    this.facts,
    this.factLines,
    this.trailing,
    this.act,
    this.selected = false,
    this.onPressed,
    this.onHold,
  });

  final Widget? leading, trailing, act;
  final String title;
  final String? facts;
  final int titleLines;
  final int? factLines;
  final bool selected;
  final VoidCallback? onPressed, onHold;

  @override
  Widget build(BuildContext context) {
    // Large text puts what a row says at its end under its words.
    final under = largeText(context) && trailing != null && act == null;
    final end = [if (!under) ?trailing, if (act != null) const StintRowSpace()];
    // What can be pressed on a row is heard, and pressed, by itself.
    return StintRow(
      // What one sees of it ends where the lines between the rows do.
      control: act == null
          ? null
          : Padding(
              padding: EdgeInsetsDirectional.only(end: GlassSizes.isDesktopOf(context) ? 4 : 10),
              child: selected && !context.isPhone ? _OnAccent(child: act!) : act,
            ),
      row: GlassListRow(
        // Part of the row to a screen reader, as its words are.
        leading: onHold == null ? leading : Semantics(onLongPress: onHold, child: leading),
        title: Text(title, maxLines: titleLines, overflow: TextOverflow.ellipsis),
        subtitle: facts == null && !under
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  if (facts case final facts?) Text(facts, maxLines: factLines ?? 3, overflow: TextOverflow.ellipsis),
                  if (under) trailing!,
                ],
              ),
        trailing: switch (end) {
          [] => null,
          [final one] => one,
          _ => Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: end),
        },
        // Beside the page it opens a row is marked; on a phone the circle at its start says it is picked.
        selected: selected && !context.isPhone,
        onTap: onPressed,
      ),
    );
  }
}

/// What stands at a row's end, under each other; large text sets it on a line of its own under the row's words.
class _Ends extends StatelessWidget {
  const _Ends(this.parts);

  final List<Widget> parts;

  @override
  Widget build(BuildContext context) => largeText(context)
      ? Wrap(spacing: 10, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: parts)
      : Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 4,
          // One alone keeps to the line of the row's name.
          children: [...parts, if (parts.length == 1) const SizedBox(height: 18)],
        );
}

/// Rows that come and go: in a section they are its rows.
class _Rows<T> extends StatelessWidget implements _HasRows {
  const _Rows(this.items, {required this.keyOf, required this.builder});

  final List<T> items;
  final Object? Function(T item) keyOf;
  final RawAnimatedRowBuilder<T> builder;

  @override
  List<Widget> rowsIn(BuildContext context) => [
    for (final item in items) KeyedSubtree(key: ValueKey(keyOf(item)), child: Builder(builder: (context) => builder(context, item))),
  ];

  @override
  Widget build(BuildContext context) => GlassAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: (context, item) => _About(item, child: builder(context, item)),
  );
}

/// What the row built here is about.
class _About extends InheritedWidget {
  const _About(this.item, {required super.child});

  final Object? item;

  static Object? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_About>()?.item;

  @override
  bool updateShouldNotify(_About old) => item != old.item;
}

/// Names and what they are, a row each.
class _Terms extends StatelessWidget implements _HasRows {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  List<Widget> rowsIn(BuildContext context) => [
    for (final (name, value, onPressed) in terms)
      GlassListRow(title: Text(name), additionalInfo: Text(value), accessory: onPressed == null ? GlassRowAccessory.none : GlassRowAccessory.chevron, onTap: onPressed),
  ];

  @override
  Widget build(BuildContext context) => GlassListSection(margin: EdgeInsets.zero, children: rowsIn(context));
}

/// Lines that unfold, a row each.
class _Folds extends StatelessWidget implements _HasRows {
  const _Folds(this.folds);

  final List<({String title, String facts, Widget child})> folds;

  @override
  List<Widget> rowsIn(BuildContext context) => [
    for (final (:title, :facts, :child) in folds)
      GlassDisclosure(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            Text(facts, style: context.kit.text(context).quiet),
          ],
        ),
        children: [Padding(padding: _inset(context), child: child)],
      ),
  ];

  @override
  Widget build(BuildContext context) => GlassListSection(margin: EdgeInsets.zero, children: rowsIn(context));
}

/// The room between a card's edge and what isn't a row on it.
EdgeInsets _inset(BuildContext context) =>
    GlassSizes.isDesktopOf(context) ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8) : const EdgeInsets.symmetric(horizontal: 20, vertical: 14);

/// [child] as something in a list's card: with a row's room beside it, unless it has that of its own.
Widget _inCard(BuildContext context, Widget child) => switch (child) {
  _Bleeds() => child,
  // A Mac's settings are rows like the others, whatever sets them; that says the name too.
  SettingLine(:final name, :final control) when GlassSizes.isDesktopOf(context) && !largeText(context) => GlassListRow(
    title: ExcludeSemantics(child: Text(name)),
    trailing: control,
  ),
  _ => Padding(
    padding: EdgeInsets.symmetric(horizontal: _inset(context).left),
    child: _HasRoom(child: child),
  ),
};

/// Whether what is built here has a row's room beside it already.
class _HasRoom extends InheritedWidget {
  const _HasRoom({required super.child});
  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_HasRoom>() != null;
  @override
  bool updateShouldNotify(_HasRoom old) => false;
}

/// Rows that belong together, a line between two of them.
class _Together extends StatelessWidget implements _Bleeds {
  const _Together(this.rows);

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final has = _HasRoom.of(context), line = context.kit.rule(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) has ? line : _inCard(context, line),
          if (has) row else _inCard(context, row),
        ],
      ],
    );
  }
}

/// A title over a card, and what stands at its end.
class _Head extends StatelessWidget {
  const _Head(this.title, {this.end});

  final String title;
  final Widget? end;

  @override
  Widget build(BuildContext context) => end == null
      ? Text(title)
      : Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: 8,
          children: [
            Expanded(child: Text(title)),
            DefaultTextStyle.merge(
              style: const TextStyle(fontWeight: FontWeight.w400, fontFeatures: [FontFeature.tabularFigures()]),
              child: end!,
            ),
          ],
        );
}

/// A part of a page under its title: rows on a list's card, or what else [child] is.
class _Section extends StatelessWidget {
  const _Section({required this.title, this.end, this.bare = false, required this.child});

  final String title;
  final Widget? end;

  /// Whether what is in it has cards of its own.
  final bool bare;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final head = _Head(title, end: end), part = child;
    if (bare) {
      final desk = GlassSizes.isDesktopOf(context), text = context.kit.text(context);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // As a list's section has its title.
          Padding(
            padding: EdgeInsets.fromLTRB(_inset(context).left, desk ? 14 : 9.4, _inset(context).left, desk ? 8 : 8.9),
            child: Semantics(
              header: true,
              child: DefaultTextStyle.merge(
                style: text.name.copyWith(color: desk ? null : text.faint),
                child: head,
              ),
            ),
          ),
          part,
          const SizedBox(height: 17.5),
        ],
      );
    }
    return GlassListSection(
      margin: EdgeInsets.zero,
      header: head,
      children: switch (part) {
        _HasRows() => (part as _HasRows).rowsIn(context),
        Lines(:final lines) => [for (final line in lines) _inCard(context, line)],
        // A table's rows keep that room beside their words themselves.
        _HoursTable() => [Padding(padding: EdgeInsets.symmetric(vertical: _inset(context).top), child: part)],
        _ => [Padding(padding: _inset(context), child: part)],
      },
    );
  }
}

/// A plain card on the page, as wide as a list's: content, not glass.
class _Card extends StatelessWidget {
  const _Card({this.room = 17.5, required this.child});

  /// The room under it, and over it.
  final double room;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final inset = GlassSizes.isDesktopOf(context) ? const EdgeInsets.all(12) : const EdgeInsets.symmetric(horizontal: 20, vertical: 16);
    // An inspector is a pane already: what is in it needs no card.
    if (StintPane.of(context) == StintPaneKind.side) return Padding(padding: inset, child: child);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: room),
      child: GlassCard(
        shadow: false,
        padding: GlassSizes.isDesktopOf(context) ? inset : EdgeInsets.zero,
        child: GlassSizes.isDesktopOf(context) ? child : _Reached(padding: inset, child: child),
      ),
    );
  }
}

/// [child] with the card's [padding] round it, where a finger that lands just beside the end of a line still meets what stands there: a sign that ends on
/// the card's edge is as easy to press as one with room round it.
class _Reached extends SingleChildRenderObjectWidget {
  const _Reached({required this.padding, required super.child});

  final EdgeInsets padding;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderReached(padding: padding, textDirection: Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderReached renderObject) => renderObject
    ..padding = padding
    ..textDirection = Directionality.of(context);
}

class _RenderReached extends RenderPadding {
  _RenderReached({required super.padding, required super.textDirection});

  static const _reach = 12.0;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTestChildren(result, position: position)) return true;
    final child = this.child;
    if (child == null) return false;
    final box = (child.parentData! as BoxParentData).offset & child.size;
    final beyond = textDirection == TextDirection.rtl ? box.left - position.dx : position.dx - box.right;
    if (beyond < 0 || beyond > _reach) return false;
    final onEdge = Offset(textDirection == TextDirection.rtl ? box.left : box.right - 1, position.dy);
    return super.hitTestChildren(result, position: onEdge);
  }
}
