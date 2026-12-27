part of '../stint_hyper_design.dart';

extension _Settings on _WorkspaceState {
  Future<void> signOut() async {
    final yes = await showHyperDialog<bool>(
      context: context,
      isAlert: true,
      builder: (ctx) => HyperDialog(
        title: Text(w.signOutMessage),
        actions: [
          HyperButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(w.cancel),
          ),
          HyperButton.primary(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(w.signOut),
          ),
        ],
      ),
    );
    if (yes == true && mounted) c.signIn(false);
  }

  Widget settings() {
    final p = c.settings;
    final me = c.personName('maya');
    Widget tile(HyperIconData icon, Color color) =>
        HyperTile(icon: HyperIcon(icon), color: color);
    // Not in a phone's bar: it opens from Today, and goes back there.
    final page = screen(
      title: w.settings,
      reading: true,
      leading: wide
          ? null
          : HyperIconButton.plain(
              icon: const HyperIcon(HyperIcons.back, weight: 2),
              semanticLabel: RawWidgetsLocalizations.of(context)
                  .backButtonTooltip,
              onPressed: () => go(Place.today),
            ),
      slivers: (width) => [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _gap,
            children: [
              HyperListGroup(
                children: [
                  HyperListTile(
                    leading: face('maya', size: 48),
                    title: Text(me),
                    subtitle: Text(w.teamName),
                    trailing: HyperButton(
                      size: HyperButtonSize.small,
                      onPressed: signOut,
                      child: Text(w.signOut),
                    ),
                  ),
                ],
              ),
              HyperListGroup(
                header: Text(w.appearance),
                children: [
                  StintFit(
                    names: [for (final a in _looks) w.appearanceName(a)],
                    letters: 5,
                    child: _Pictures(
                      label: w.appearance,
                      value: p.appearance,
                      names: {for (final a in _looks) a: w.appearanceName(a)},
                      onChanged: (a) => p.update(() => p.appearance = a),
                    ),
                  ),
                ],
              ),
              HyperListGroup(
                children: [
                  _Choice(
                    leading: tile(HyperIcons.type, const Color(0xFF3482FF)),
                    name: w.textSize,
                    value: p.scale == null ? w.system : w.percent(p.scale!),
                    entries: [
                      for (final n in const [null, 1.0, 1.5, 2.0])
                        HyperMenuEntry(
                          label: n == null ? w.system : w.percent(n),
                          checked: n == p.scale,
                          onPressed: () => p.update(() => p.scale = n),
                        ),
                    ],
                  ),
                  _Choice(
                    leading: tile(HyperIcons.globe, const Color(0xFF17B26A)),
                    name: w.languageLabel,
                    value: p.language.nativeName,
                    entries: [
                      for (final l in StintLanguage.values)
                        HyperMenuEntry(
                          label: l.nativeName,
                          checked: l == p.language,
                          onPressed: () => p.update(() => p.language = l),
                        ),
                    ],
                  ),
                ],
              ),
              HyperCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    Row(
                      spacing: 14,
                      children: [
                        tile(HyperIcons.target, const Color(0xFFFF6700)),
                        Expanded(
                          child: Text(
                            w.weekTarget,
                            style: theme.textTheme.bodyStrong,
                          ),
                        ),
                        Text(
                          w.duration(p.weekTarget),
                          style: theme.textTheme.secondary,
                        ),
                      ],
                    ),
                    HyperSlider(
                      value: p.weekTarget / 60,
                      min: 5,
                      max: 60,
                      divisions: 55,
                      label: w.duration(p.weekTarget),
                      semanticLabel: w.weekTarget,
                      onChanged: (hours) =>
                          p.update(() => p.weekTarget = (hours * 60).round()),
                    ),
                  ],
                ),
              ),
              HyperListGroup(
                header: Text(w.about),
                children: [
                  HyperListTile(
                    leading: tile(
                      HyperIcons.infoFilled,
                      const Color(0xFF9AA0A8),
                    ),
                    title: const Text('Stint'),
                    subtitle: Text(w.aboutDetail),
                  ),
                  HyperListTile(
                    leading: tile(HyperIcons.compass, const Color(0xFF3482FF)),
                    title: Text(w.takeTour),
                    showArrow: true,
                    onTap: takeTour,
                  ),
                ],
              ),
              // A phone has no keyboard to press them on.
              if (wide)
                HyperListGroup(
                  header: Text(w.commands),
                  children: [
                    for (final (label, key) in [
                      (w.findCommand, LogicalKeyboardKey.keyK),
                      (w.save, LogicalKeyboardKey.keyS),
                    ])
                      HyperListTile(
                        title: Text(label),
                        trailing: HyperKbd(stintShortcut(context, key)),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
    if (wide) return page;
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) go(Place.today);
      },
      child: page,
    );
  }
}

// Light, dark or as the device: a small picture of each to choose from.
const _looks = [Appearance.light, Appearance.dark, Appearance.system];

class _Pictures extends StatelessWidget {
  const _Pictures({
    required this.label,
    required this.value,
    required this.names,
    required this.onChanged,
  });
  final String label;
  final Appearance value;
  final Map<Appearance, String> names;
  final ValueChanged<Appearance> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: label,
    child: RadioGroup<Appearance>(
      groupValue: value,
      onChanged: (a) => onChanged(a ?? value),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 18,
          children: [
            for (final MapEntry(key: look, value: name) in names.entries)
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 108),
                  child: _Picture(look, name, chosen: look == value),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _Picture extends StatefulWidget {
  const _Picture(this.look, this.name, {required this.chosen});
  final Appearance look;
  final String name;
  final bool chosen;

  @override
  State<_Picture> createState() => _PictureState();
}

class _PictureState extends State<_Picture> {
  final node = FocusNode();

  @override
  void dispose() {
    node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    final accent = theme.feel.accent ?? theme.colors.accent;
    final still = rawReduceMotionOf(context);
    return MergeSemantics(
      child: RawRadio<Appearance>(
        value: widget.look,
        groupRegistry: RadioGroup.maybeOf<Appearance>(context),
        mouseCursor: const WidgetStatePropertyAll(SystemMouseCursors.click),
        toggleable: false,
        focusNode: node,
        autofocus: false,
        enabled: true,
        builder: (context, radio) {
          final focused = radio.states.contains(WidgetState.focused);
          return MetaData(
            behavior: HitTestBehavior.opaque,
            child: Column(
              spacing: 15,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AspectRatio(
                      aspectRatio: 108 / 150,
                      child: CustomPaint(painter: _PicturePainter(widget.look)),
                    ),
                    Positioned.fill(
                      left: -5.5,
                      top: -5.5,
                      right: -5.5,
                      bottom: -5.5,
                      child: AnimatedScale(
                        scale: widget.chosen || still ? 1 : .96,
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutBack,
                        child: AnimatedOpacity(
                          opacity: widget.chosen ? 1 : 0,
                          duration: const Duration(milliseconds: 150),
                          child: DecoratedBox(
                            decoration: ShapeDecoration(
                              shape: RoundedSuperellipseBorder(
                                borderRadius: BorderRadius.circular(19),
                                side: BorderSide(color: accent, width: 2.8),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                // The keyboard is on the chosen one: its name gets the frame.
                DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: StadiumBorder(
                      side: focused
                          ? BorderSide(color: accent, width: 2)
                          : BorderSide.none,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      widget.name,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.control.copyWith(
                        color: widget.chosen ? accent : theme.colors.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// A page with two rows and a button, in light, in dark, or half and half.
class _PicturePainter extends CustomPainter {
  const _PicturePainter(this.look);
  final Appearance look;

  static const _light = (
    Color(0xFFE8EBF1),
    Color(0xFFFFFFFF),
    Color(0xFFCDD3DF),
  );
  static const _dark = (
    Color(0xFF000000),
    Color(0xFF242424),
    Color(0xFF5A5A5A),
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 108, size.height / 150)
      ..clipRSuperellipse(
        RSuperellipse.fromLTRBR(0, 0, 108, 150, const Radius.circular(14)),
      );
    switch (look) {
      case Appearance.light:
        _page(canvas, _light);
      case Appearance.dark:
        _page(canvas, _dark);
      case Appearance.system:
        _page(canvas, _light);
        canvas.clipRect(const Rect.fromLTRB(54, 0, 108, 150));
        _page(canvas, _dark);
    }
    canvas.restore();
  }

  static void _page(Canvas canvas, (Color, Color, Color) colors) {
    final (ground, card, words) = colors;
    void bar(double x, double y, double w, double h, double r, Color color) =>
        canvas.drawRRect(
          RRect.fromLTRBR(x, y, x + w, y + h, Radius.circular(r)),
          Paint()..color = color,
        );
    canvas.drawColor(ground, BlendMode.srcOver);
    bar(12, 22, 46, 9, 4.5, words);
    for (final y in const [44.0, 82.0]) {
      bar(10, y, 88, 31, 8, card);
      bar(18, y + 12, 34, 7, 3.5, words);
      bar(74, y + 10, 17, 10, 5, const Color(0xFF3482FF));
    }
    bar(26, 126, 56, 15, 7.5, card);
  }

  @override
  bool shouldRepaint(_PicturePainter old) => look != old.look;
}
