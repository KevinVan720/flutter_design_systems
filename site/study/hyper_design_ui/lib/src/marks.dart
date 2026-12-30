part of '../stint_hyper_design.dart';

/// The studio's own projects: a sign and a colour each, on a round tile as the
/// rows of HyperOS's Settings have them.
const _projectSigns = [
  HyperIcons.palette,
  HyperIcons.book,
  HyperIcons.brush,
  HyperIcons.flag,
  HyperIcons.picture,
];

/// The signs a new project can have.
const _newProjectSigns = [
  HyperIcons.star,
  HyperIcons.globe,
  HyperIcons.shop,
  HyperIcons.bell,
  HyperIcons.puzzle,
  HyperIcons.calendarFilled,
  HyperIcons.compass,
  HyperIcons.grid,
];

/// The projects' colours, the studio's own first.
const _projectColors = [
  Color(0xFF3482FF),
  Color(0xFF7667F8),
  Color(0xFFFF6700),
  Color(0xFF17B26A),
  Color(0xFFE99A00),
  Color(0xFFF0453C),
  Color(0xFF12A5A0),
  Color(0xFFDB5089),
];

const _faceColors = {
  'maya': Color(0xFF3482FF),
  'sam': Color(0xFFEE6000),
  'noor': Color(0xFF7667F8),
  'inez': Color(0xFF14A05E),
  'leo': Color(0xFFD98E04),
  'quill': Color(0xFF4657C8),
  'tally': Color(0xFF148577),
  'pin': Color(0xFFC63D6B),
};

/// Each agent's sign for what it does.
const _agentSigns = {
  'quill': HyperIcons.edit,
  'tally': HyperIcons.timerFilled,
  'pin': HyperIcons.flag,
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
  Widget build(BuildContext context) => HyperTile(
    icon: HyperIcon(switch (context.crew.signOf(project)) {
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
        ? HyperAvatar(
            size: size,
            semanticLabel: name,
            initials: initialsOf(context.words.avatarName(name)),
            style: HyperStyle(
              backgroundColor: WidgetStatePropertyAll(_faceColors[who]),
              foregroundColor: WidgetStatePropertyAll(
                lettersOn(_faceColors[who]!, dark: const Color(0xE6000000)),
              ),
            ),
          )
        // Round, however little room it has.
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: HyperTile(
              size: _grown(context, size),
              semanticLabel: name,
              icon: HyperIcon(sign),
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

  final HyperIconData icon;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;

  /// Whether it begins something: on a phone a place's own stands beside the
  /// bar.
  final bool begins;

  @override
  Widget build(BuildContext context) => HyperTooltip(
    message: hint ?? label,
    child: HyperIconButton.plain(
      icon: HyperIcon(icon),
      semanticLabel: label,
      onPressed: onPressed,
    ),
  );
}

/// A value at a row's end that opens the others, with HyperOS's double arrow.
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
  Widget build(BuildContext context) => HyperMenu(
    semanticLabel: label,
    entries: [
      for (final (i, name) in names.indexed)
        HyperMenuEntry(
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
        final c = context.colors, ink = c.inkMuted;
        return RawTapTargetPadding(
          child: HyperSurface(
            states: states,
            face: HyperFace(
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
                  HyperIcon(HyperIcons.updown, size: 17, color: c.mark),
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
    final list = HyperDescriptionList(
      stacked: largeText(context),
      items: [
        for (final (name, value, onPressed) in terms)
          HyperDescription(
            term: Text(name),
            details: onPressed == null
                ? Text(value)
                : HyperLink(onPressed: onPressed, child: Text(value)),
          ),
      ],
    );
    return _On.of(context) == null ? HyperCard(child: list) : list;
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
      HyperCard(
        style: const HyperStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.zero),
        ),
        child: StintRoom(
          padding: const EdgeInsets.all(16),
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
    final ink = context.colors.accent;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) => HyperSurface(
        states: states,
        face: HyperFace(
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
      _On(_Ground.group, child: HyperListGroup(children: rows));
}

/// A line of a group that is no row of HyperOS's own.
class _Line extends StatelessWidget {
  const _Line({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: child,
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
          return HyperSurface(
            face: HyperFace(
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
                  HyperIcon(
                    open ? HyperIcons.chevronDown : HyperIcons.chevronEnd,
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

/// As wide as a picture of [size] gets beside the reader's text.
double _grown(BuildContext context, double size) =>
    size * (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1, 1.4);

/// A few days as bars with round ends, today's in the accent.
class _Days extends StatelessWidget {
  const _Days({
    required this.label,
    required this.names,
    required this.minutes,
    required this.today,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final int today;

  static const double _height = 96;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, type = context.look.textTheme, w = context.words;
    final most = minutes.fold(60, math.max);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Row(
        children: [
          for (final (i, minutes) in minutes.indexed)
            Expanded(
              child: Semantics(
                container: true,
                label: names[i],
                value: w.duration(minutes),
                excludeSemantics: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    SizedBox(
                      height: _height,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: SizedBox(
                          width: 18,
                          height: math.max(4, _height * minutes / most),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: i == today ? context.accent : c.bars,
                              borderRadius: BorderRadius.circular(
                                minutes == 0 ? 2 : 6 * context.corners,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Text(
                      names[i],
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                      style: type.caption.copyWith(
                        color: i == today ? c.ink : c.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
