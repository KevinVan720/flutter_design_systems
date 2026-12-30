part of '../stint_brutal.dart';

/// What a cell of the sheet is printed on. The colour is kept for what waits
/// for Maya, the ink for what is open or running; everything else is paper.
enum _Ground { paper, waits, ink }

/// [child] on a [ground]: the parts in it take the ground's ink, rules and
/// buttons.
class _On extends StatelessWidget {
  const _On(this.ground, {required this.child});

  final _Ground ground;
  final Widget child;

  static BrutalThemeData _themeOf(BrutalThemeData theme, _Ground ground) {
    final c = theme.colors;
    if (ground == _Ground.paper) return theme;
    final waits = ground == _Ground.waits;
    final paper = waits ? c.lead : c.foreground;
    // On a coloured page the ink's own words are white, as its pieces are.
    final ink = waits
        ? c.onBlock
        : theme.shape == null
        ? c.paper
        : c.surface;
    // A button on the colour is a piece of paper: in dark mode as white as
    // the page's words are.
    final surface = !waits
        ? paper
        : c.brightness == Brightness.dark
        ? Color.lerp(c.foreground, const Color(0xFFFFFFFF), .5)
        : c.surface;
    // Where the ink is the signal, the colour's own ink is it here.
    final inked = waits && c.signal == c.foreground;
    final colors = c.copyWith(
      brightness: waits ? Brightness.light : null,
      paper: paper,
      surface: surface,
      signal: inked ? ink : null,
      onSignal: inked ? surface : null,
      foreground: ink,
      textMuted: Color.lerp(ink, paper, .22),
      disabled: Color.lerp(ink, paper, .45),
    );
    return theme.copyWith(
      colors: colors,
      textTheme: BrutalTextTheme.from(colors, typeface: theme.typeface)
          .copyWith(
            headline: theme.textTheme.headline.copyWith(color: ink),
            title: theme.textTheme.title.copyWith(color: ink),
            label: theme.textTheme.label.copyWith(color: ink),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = _themeOf(context.brutalTheme, ground);
    return ground == _Ground.paper
        ? child
        : BrutalTheme(
            data: theme,
            child: IconTheme.merge(
              data: IconThemeData(color: theme.colors.foreground),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: theme.colors.foreground),
                child: child,
              ),
            ),
          );
  }
}

/// Where a part stands: on the sheet itself, or in a cell of it, whose words
/// keep their room from its rules.
class _InCell extends InheritedWidget {
  const _InCell(this.padded, {required super.child});

  /// Whether the cell keeps that room itself, or each of its rows does.
  final bool padded;

  static bool? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InCell>()?.padded;

  @override
  bool updateShouldNotify(_InCell oldWidget) => padded != oldWidget.padded;
}

/// A cell of the sheet, a rule under it. In a style whose pieces have corners
/// of their own the sheet is cut up: each cell is a piece on the page.
class _Cell extends StatelessWidget {
  const _Cell({
    this.ground = _Ground.paper,
    this.padding,
    this.rows = false,
    required this.child,
  });

  final _Ground ground;

  /// The room round the [child]; null: a cell's own.
  final EdgeInsets? padding;

  /// Whether the [child] is rows, which go to the cell's sides.
  final bool rows;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final page = context.brutalTheme, kit = context.sheet;
    final theme = _On._themeOf(page, ground);
    final inside = _On(
      ground,
      child: _InCell(
        !rows,
        child: rows
            ? child
            : StintRoom(padding: padding ?? kit.room(context), child: child),
      ),
    );
    if (kit.cut) {
      return BrutalSurface(
        clipBehavior: rows ? Clip.antiAlias : Clip.none,
        decoration: BrutalSurfaceDecoration(
          fill: ground == _Ground.paper
              ? page.colors.surface
              : theme.colors.paper,
          border: page.ruleColor,
          foreground: theme.colors.foreground,
          shadow: page.shadowColor,
        ),
        child: inside,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: rawReduceMotionOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 160),
          color: theme.colors.paper,
          child: inside,
        ),
        const BrutalRule(),
      ],
    );
  }
}

/// Rows under each other with a rule between each two.
class _Ruled extends StatelessWidget {
  const _Ruled(this.rows);

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, row) in rows.indexed) ...[
        if (i > 0) const BrutalRule(),
        row,
      ],
    ],
  );
}

/// Two parts of a page beside each other, a rule between them to the page's
/// end.
class _Beside extends StatelessWidget {
  const _Beside(this.first, this.second, {this.shares = (1, 1), this.width});

  final Widget first, second;
  final (int, int) shares;

  /// How wide the second is, where that is not a share.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final cut = context.sheet.cut, theme = context.brutalTheme;
    final rule = theme.borderWidth;
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: cut ? context.sheet.gutter : rule,
      children: [
        Expanded(
          flex: shares.$1,
          child: PagePart(child: first),
        ),
        if (width case final width?)
          SizedBox(
            width: width,
            child: PagePart(child: second),
          )
        else
          Expanded(
            flex: shares.$2,
            child: PagePart(child: second),
          ),
      ],
    );
    return cut
        ? row
        : CustomPaint(
            painter: _BetweenPainter(
              theme.ruleColor,
              rule: rule,
              second: width,
              share: shares.$1 / (shares.$1 + shares.$2),
              direction: Directionality.of(context),
            ),
            child: row,
          );
  }
}

class _BetweenPainter extends CustomPainter {
  const _BetweenPainter(
    this.color, {
    required this.rule,
    required this.second,
    required this.share,
    required this.direction,
  });

  final Color color;
  final double rule, share;
  final double? second;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final first = second == null
        ? (size.width - rule) * share
        : size.width - rule - second!;
    final x = direction == TextDirection.ltr
        ? first
        : size.width - first - rule;
    // On to the foot of the window, where the page is shorter.
    canvas.drawRect(
      Rect.fromLTWH(x, 0, rule, math.max(size.height, 4000)),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BetweenPainter old) =>
      color != old.color ||
      rule != old.rule ||
      second != old.second ||
      share != old.share ||
      direction != old.direction;
}

/// Cells beside each other, as many to a line as there is room for, a rule
/// between each two. All of a line are as high as the highest.
class _Grid extends StatelessWidget {
  const _Grid(this.cells, {required this.across});

  final List<Widget> cells;
  final int across;

  @override
  Widget build(BuildContext context) {
    final cut = context.sheet.cut, gutter = context.sheet.gutter;
    Widget line(int from) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: cut ? gutter : 0,
        children: [
          for (var i = from; i < from + across; i++) ...[
            if (!cut && i > from) const BrutalRule(vertical: true),
            Expanded(
              child: i < cells.length ? cells[i] : const SizedBox.shrink(),
            ),
          ],
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: cut ? gutter : 0,
      children: [
        for (var from = 0; from < cells.length; from += across) ...[
          line(from),
          if (!cut) const BrutalRule(),
        ],
      ],
    );
  }
}

/// A cell to be pressed. Pressed, it turns over: its paper to ink, its ink to
/// paper.
class _PressCell extends StatelessWidget {
  const _PressCell({
    super.key,
    this.ground = _Ground.paper,
    this.selected = false,
    this.marked,
    this.checked,
    this.expanded,
    this.piece = false,
    required this.label,
    required this.onPressed,
    required this.child,
  });

  final _Ground ground;

  /// Whether it is the open one, which is printed in ink.
  final bool selected;

  /// What a screen reader is told of [selected]; null: nothing.
  final bool? marked;

  /// Whether it is ticked, where it can be.
  final bool? checked;

  /// Whether what is under it shows, where it opens and shuts that.
  final bool? expanded;

  /// Whether it is a piece of its own, where the sheet is cut up.
  final bool piece;
  final String label;
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    selected: selected,
    semanticSelected: marked,
    checked: checked,
    expanded: expanded,
    semanticLabel: label,
    excludeSemantics: true,
    builder: (context, states, _) {
      final page = context.brutalTheme;
      final on = states.contains(WidgetState.pressed) || selected
          ? _Ground.ink
          : ground;
      final theme = _On._themeOf(page, on);
      final fill =
          on == _Ground.paper &&
              context.sheet.cut &&
              (piece || _InCell.of(context) != null)
          ? page.colors.surface
          : theme.colors.paper;
      final mark = CustomPaint(
        foregroundPainter: states.contains(WidgetState.focused)
            ? BrutalInsetFocusPainter(theme.focusColorOn(fill))
            : states.contains(WidgetState.hovered) &&
                  !states.contains(WidgetState.pressed)
            ? BrutalKeyedRowPainter(theme.colors.foreground)
            : null,
        child: _On(on, child: child),
      );
      return ColoredBox(color: fill, child: mark);
    },
  );
}
