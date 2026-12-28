part of '../stint_one_design.dart';

/// The studio's own projects: a sign and a colour each, on a round tile as the
/// rows of Samsung's Settings have them.
const _projectSigns = [
  OneIcons.palette,
  OneIcons.book,
  OneIcons.brush,
  OneIcons.flag,
  OneIcons.picture,
];

/// The signs a new project can have.
const _newProjectSigns = [
  OneIcons.star,
  OneIcons.globe,
  OneIcons.shop,
  OneIcons.bell,
  OneIcons.puzzle,
  OneIcons.calendarFilled,
  OneIcons.compass,
  OneIcons.grid,
];

/// The projects' colours, the studio's own first.
const _projectColors = [
  Color(0xFF3979FF),
  Color(0xFF1FA294),
  Color(0xFFF08A3C),
  Color(0xFF6F59F9),
  Color(0xFFE8A317),
  Color(0xFFDB5089),
  Color(0xFF2AA568),
  Color(0xFF3B9FD8),
];

const _faceColors = {
  'maya': Color(0xFF3979FF),
  'sam': Color(0xFFE8641E),
  'noor': Color(0xFF6F59F9),
  'inez': Color(0xFF2AA568),
  'leo': Color(0xFFE8A317),
  'quill': Color(0xFF4657C8),
  'tally': Color(0xFF148577),
  'pin': Color(0xFFC63D6B),
};

/// Each agent's sign for what it does.
const _agentSigns = {
  'quill': OneIcons.edit,
  'tally': OneIcons.hourglass,
  'pin': OneIcons.flag,
};

int _indexOf(String project) =>
    math.max(0, everyProject.indexWhere((p) => p.id == project));

Color _projectColor(BuildContext context, String project) =>
    _projectColors[(context.crew.signOf(project)?.hue ?? _indexOf(project)) %
        _projectColors.length];

/// A project's sign on a tile in its colour.
class _ProjectTile extends StatelessWidget {
  const _ProjectTile(this.project, {this.size = 27});

  final String project;
  final double size;

  @override
  Widget build(BuildContext context) => OneTile(
    icon: OneIcon(switch (context.crew.signOf(project)) {
      (:final sign, hue: _)? => _newProjectSigns[sign],
      null => _projectSigns[_indexOf(project)],
    }),
    color: _projectColor(context, project),
    size: size,
  );
}

/// The colour of a part of a bar: a teammate's, a project's or the next one.
Color _shadeOf(BuildContext context, StudioShare share, int at) =>
    switch (share) {
      StudioShare(:final who?) => _faceColors[who]!,
      StudioShare(:final project?) => _projectColor(context, project),
      _ => _projectColors[at % _projectColors.length],
    };

/// A teammate's picture: a person's initials, an agent's sign.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36});

  final String who;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = context.crew.c.personName(who), sign = _agentSigns[who];
    return sign == null
        ? OneAvatar(
            size: size,
            semanticLabel: name,
            initials: initialsOf(context.words.avatarName(name)),
            style: OneStyle(
              backgroundColor: WidgetStatePropertyAll(_faceColors[who]),
            ),
          )
        // Round, however little room it has.
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: OneTile(
              size: OneAvatar.sizeAt(context, size),
              semanticLabel: name,
              icon: OneIcon(sign),
              color: _faceColors[who],
            ),
          );
  }
}

/// A button with a sign for its words, which stand beside it under a pointer.
class _Tool extends StatelessWidget {
  const _Tool(
    this.icon, {
    required this.label,
    required this.onPressed,
    this.hint,
    this.begins = false,
  });

  final OneIconData icon;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;

  /// Whether it begins something: on a phone a place's own stands beside the
  /// bar.
  final bool begins;

  @override
  Widget build(BuildContext context) => OneTooltip(
    message: hint ?? label,
    child: OneIconButton.plain(
      icon: OneIcon(icon),
      semanticLabel: label,
      onPressed: onPressed,
    ),
  );
}

/// A value at a row's end, in the accent, that opens the others: Samsung's own
/// rows have it so.
class _Pick extends StatelessWidget {
  const _Pick({
    required this.label,
    required this.value,
    required this.names,
    required this.onChanged,
  });

  final String label;
  final int value;
  final List<String> names;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => OneMenu(
    semanticLabel: label,
    entries: [
      for (final (i, name) in names.indexed)
        OneMenuEntry(
          label: name,
          checked: i == value,
          onPressed: () => onChanged(i),
        ),
    ],
    builder: (context, anchor) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      semanticLabel: label,
      semanticValue: names[value],
      excludeSemantics: true,
      builder: (context, states, _) {
        final ink = context.colors.accentInk;
        return RawTapTargetPadding(
          child: OneSurface(
            states: states,
            face: OneFace(
              fill: ink.withValues(alpha: 0),
              radius: 100,
              line: states.contains(WidgetState.focused) ? 1 : 0,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 0, 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Flexible(
                    child: Text(
                      names[value],
                      textAlign: TextAlign.end,
                      // As large as the name before it.
                      style: context.look.textTheme.body.copyWith(color: ink),
                    ),
                  ),
                  OneIcon(OneIcons.updown, size: 16, color: ink),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// Names and what they are.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) {
    final list = OneDescriptionList(
      stacked: largeText(context),
      items: [
        for (final (name, value, onPressed) in terms)
          OneDescription(
            term: Text(name),
            details: onPressed == null
                ? Text(value)
                : OneLink(onPressed: onPressed, child: Text(value)),
          ),
      ],
    );
    return _On.of(context) == null ? OneCard(child: list) : list;
  }
}

/// A field that starts with [value].
class _StartsWith extends StatefulWidget {
  const _StartsWith(this.value, {required this.builder});

  final String value;
  final Widget Function(BuildContext context, TextEditingController controller)
  builder;

  @override
  State<_StartsWith> createState() => _StartsWithState();
}

class _StartsWithState extends State<_StartsWith> {
  late final controller = TextEditingController(text: widget.value);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, controller);
}

enum _Ground { card, group }

/// What a part of a page stands on already: a card, or a place in a group of
/// rows, which is a card too. One is framed twice.
class _On extends InheritedWidget {
  const _On(this.ground, {required super.child});

  final _Ground ground;

  static _Ground? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_On>()?.ground;

  @override
  bool updateShouldNotify(_On oldWidget) => ground != oldWidget.ground;
}

/// A card that says so to what stands on it.
class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      // Its room hears a press beside a sign that ends on the edge.
      OneCard(
        style: const OneStyle(padding: WidgetStatePropertyAll(EdgeInsets.zero)),
        child: StintRoom(
          padding: const EdgeInsets.all(18),
          child: _On(_Ground.card, child: child),
        ),
      );
}

/// What a line of words offers: a word of it, as Undo after what was done.
class _Word extends StatelessWidget {
  const _Word(this.label, {required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final ink = context.colors.accentInk;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) => OneSurface(
        states: states,
        face: OneFace(
          fill: ink.withValues(alpha: 0),
          radius: 8,
          line: states.contains(WidgetState.focused) ? 1 : 0,
        ),
        child: Text(
          label,
          style: context.look.textTheme.secondary.copyWith(
            color: ink,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Rows of one white group, with a line between them.
class _Group extends StatelessWidget {
  const _Group(this.rows);

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) =>
      _On(_Ground.group, child: OneListGroup(children: rows));
}

/// A line of a group that is no row of One UI's own, with the line over it that
/// parts the rows.
class _Line extends StatelessWidget {
  const _Line({required this.first, required this.child});

  final bool first;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!first) const OneDivider(indent: 16),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: child,
      ),
    ],
  );
}

/// What is open, for a list that doesn't know it itself.
class _OpenRow extends InheritedWidget {
  const _OpenRow(this.id, {required super.child});

  final String? id;

  static String? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OpenRow>()?.id;

  @override
  bool updateShouldNotify(_OpenRow old) => id != old.id;
}

/// Says to the row in it that it is the open one.
class _IsOpen extends InheritedWidget {
  const _IsOpen({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_IsOpen>() != null;

  @override
  bool updateShouldNotify(_IsOpen old) => false;
}

/// How far a project is: a bar for each of its steps, dark up to [now].
class _Steps extends StatelessWidget {
  const _Steps({required this.names, required this.now});

  final List<String> names;
  final int now;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, text = context.kit.text(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            spacing: 7,
            children: [
              for (final i in names.indexed)
                Expanded(
                  child: SizedBox(
                    height: 8,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: const StadiumBorder(),
                        color: i.$1 <= now ? c.accent : c.track,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Text(
                  names[now],
                  style: text.quiet.copyWith(color: c.ink),
                ),
              ),
              Text(
                RawWidgetsLocalizations.of(context)
                    .tourStepLabel(now + 1, names.length),
                style: text.quiet,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A quiet line that unfolds what is under it.
class _Fold extends StatelessWidget {
  const _Fold(this.label, {required this.open, required this.onPressed});

  final String label;
  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      expanded: open,
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: label,
        excludeSemantics: true,
        builder: (context, states, _) {
          final c = context.colors, quiet = context.kit.text(context).quiet;
          final active =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed);
          final ink = active ? c.ink : c.inkMuted;
          return OneSurface(
            face: OneFace(
              fill: c.ink.withValues(alpha: 0),
              radius: 6,
              line: states.contains(WidgetState.focused) ? 1 : 0,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 28),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Flexible(
                    child: Text(label, style: quiet.copyWith(color: ink)),
                  ),
                  OneIcon(
                    open ? OneIcons.chevronDown : OneIcons.chevronEnd,
                    size: 16,
                    color: ink,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}
