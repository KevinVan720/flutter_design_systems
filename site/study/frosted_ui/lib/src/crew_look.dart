part of '../stint_frosted.dart';

/// The crew for everything under it. It stands above the app's navigator, so
/// a menu, a sheet and a dialog read it too.
class _CrewScope extends InheritedNotifier<StintCrew> {
  const _CrewScope({
    required StintCrew crew,
    required this.workspace,
    required super.child,
  }) : super(notifier: crew);

  final GlobalKey<_WorkspaceState> workspace;
}

extension _Crew on BuildContext {
  /// The crew: who reads it is built again when it changes.
  StintCrew get crew =>
      dependOnInheritedWidgetOfExactType<_CrewScope>()!.notifier!;

  _WorkspaceState get host =>
      getInheritedWidgetOfExactType<_CrewScope>()!.workspace.currentState!;

  StintWords get words => crew.c.words;

  FrostedTextTheme get type => frostedTheme.textTheme;
  FrostedColorScheme get ink => frostedTheme.colorScheme;
  bool get isPhone => MediaQuery.sizeOf(this).width < 600;

  /// A row's own words: a task, a file, a rule.
  TextStyle get rowStyle => type.bodyMedium.copyWith(
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w500,
    color: ink.textPrimary,
  );

  TextStyle get quietStyle => type.bodySmall.copyWith(color: ink.textSecondary);
}

const _agentSigns = <String, IconData>{
  'quill': LucideIcons.feather,
  'tally': LucideIcons.tally5,
  'pin': LucideIcons.pin,
};

/// Each teammate's own hue, the same in every chart.
const _hues = <String, int>{
  'quill': 0,
  'tally': 6,
  'pin': 2,
  'leo': 0,
  'sam': 5,
  'noor': 3,
  'inez': 7,
  'maya': 1,
};

FrostedHue _hueOf(BuildContext context, String who) =>
    context.frostedTheme.hue(_hues[who] ?? 4);

/// The signs a new project can have.
const _projectSigns = [
  LucideIcons.leaf,
  LucideIcons.map,
  LucideIcons.camera,
  LucideIcons.palette,
  LucideIcons.bird,
  LucideIcons.trees,
  LucideIcons.megaphone,
  LucideIcons.store,
];

/// A teammate's picture. People are round with their initials, agents a
/// coloured tile with a sign, so that nobody takes one for the other.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36});

  final String who;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = context.crew.c.personName(who);
    final sign = _agentSigns[who];
    final hue = _hueOf(context, who);
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: sign == null
              ? FittedBox(
                  child: FrostedAvatar(
                    _initials(name),
                    size: FrostedAvatarSize.small,
                  ),
                )
              : DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(size * .3),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [hue.a, hue.b],
                    ),
                    border: Border.all(color: const Color(0x59FFFFFF)),
                  ),
                  child: Icon(sign, size: size * .5, color: hue.foregroundDeep),
                ),
        ),
      ),
    );
  }
}

/// A talk's picture: its project's sign, the face it is with, or two faces.
class _TalkFace extends StatelessWidget {
  const _TalkFace(this.talk, {this.size = 36});

  final Talk talk;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (talk.project case final project?) return _ProjectMark(project);
    if (talk.only case final who?) return _Face(who, size: size);
    if (talk.members.length < 2) return _Face('maya', size: size);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          Positioned.directional(
            textDirection: Directionality.of(context),
            top: 0,
            end: 0,
            child: _Face(talk.members[1], size: size * .68),
          ),
          Positioned.directional(
            textDirection: Directionality.of(context),
            bottom: 0,
            start: 0,
            child: _Face(talk.members[0], size: size * .68),
          ),
        ],
      ),
    );
  }
}

/// A project's sign and hue.
(IconData, FrostedHue) _signOf(BuildContext context, String project) {
  final crew = context.crew, t = context.frostedTheme;
  if (crew.signOf(project) case (:final sign, :final hue)?) {
    return (_projectSigns[sign], t.hue(hue));
  }
  final i = everyProject.indexWhere((p) => p.id == project);
  return (_projectIcons[math.max(0, i)], t.hue(math.max(0, i)));
}

class _ProjectMark extends StatelessWidget {
  const _ProjectMark(this.project, {this.small = false});

  final String project;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final (icon, hue) = _signOf(context, project);
    return FrostedIconMark(
      Icon(icon),
      hue: hue,
      size: small ? FrostedMarkSize.small : FrostedMarkSize.regular,
    );
  }
}

/// Words with the teammates named in them set apart.
InlineSpan _spoken(BuildContext context, String text, TextStyle style) {
  // A name counts in each language: what was typed stays as it was.
  final ids = {
    for (final p in team)
      for (final language in StintLanguage.values)
        StintWords(language).firstName(p.name.inLanguage(language)): p.id,
    for (final a in agents) a.name: a.id,
  };
  final names = RegExp('@(${ids.keys.map(RegExp.escape).join('|')})');
  final spans = <InlineSpan>[];
  var from = 0;
  for (final m in names.allMatches(text)) {
    if (m.start > from) {
      spans.add(TextSpan(text: text.substring(from, m.start)));
    }
    final who = ids[m[1]]!;
    spans.add(
      TextSpan(
        text: m[0],
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: agentOf(who) == null
              ? context.ink.textPrimary
              : _hueOf(context, who).foreground,
        ),
      ),
    );
    from = m.end;
  }
  spans.add(TextSpan(text: text.substring(from)));
  return TextSpan(style: style, children: spans);
}

/// A quiet line of facts, one after the other.
class _Facts extends StatelessWidget {
  const _Facts(this.facts, {this.maxLines});
  final List<String> facts;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Text(
    facts.where((f) => f.isNotEmpty).join(context.words.dot),
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    style: context.quietStyle,
  );
}

/// A card with a heading, and a command at its end.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});

  final String title;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) => FrostedCard(
    padding: EdgeInsets.all(context.isPhone ? 16 : 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: context.type.titleLarge),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    ),
  );
}

/// A value that opens a small menu, in a quiet button with an arrow.
class _PickOne<T> extends StatelessWidget {
  const _PickOne({
    required this.value,
    required this.options,
    required this.onChanged,
    required this.label,
  });

  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) => Builder(
    builder: (anchor) => FrostedButton.glass(
      size: FrostedButtonSize.small,
      semanticLabel: '$label: ${options.firstWhere((o) => o.$1 == value).$2}',
      onPressed: () async {
        final chosen = await FrostedMenu.show<int>(
          anchor,
          semanticLabel: label,
          items: [
            for (final (i, o) in options.indexed)
              FrostedMenuItem(i, Text(o.$2), checked: o.$1 == value),
          ],
        );
        if (chosen != null) onChanged(options[chosen].$1);
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Flexible(
            child: Text(
              options.firstWhere((o) => o.$1 == value).$2,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(LucideIcons.chevronDown, size: 14),
        ],
      ),
    ),
  );
}

/// How wide the widest of [words] is in [style], but no less than [least] at
/// the reader's text size: the width of a column of days or hours. [gap] is
/// the room after it.
double _widest(
  BuildContext context,
  Iterable<String> words,
  TextStyle style, {
  required double least,
  double gap = 0,
}) {
  final scaler = MediaQuery.textScalerOf(context);
  return [
    scaler.scale(least),
    for (final word in words)
      TextPainter.computeWidth(
            text: TextSpan(text: word, style: style),
            textDirection: Directionality.of(context),
            textScaler: scaler,
          ).ceilToDouble() +
          gap,
  ].reduce(math.max);
}
