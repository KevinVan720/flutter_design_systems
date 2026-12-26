part of '../stint_northern_lights.dart';

extension _Settings on _WorkspaceState {
  Future<void> signOut() async {
    final yes = await showAuroraDialog<bool>(
      context: context,
      isAlert: true,
      builder: (ctx) => AuroraDialog(
        title: Text(w.signOutMessage),
        actions: [
          AuroraButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(w.cancel),
          ),
          AuroraButton.primary(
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
    final type = theme.textTheme;
    final account = _Section(
      title: w.account,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AuroraAvatar(initials: _initials(me)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(me, style: type.bodyStrong),
                    Text(w.teamName, style: type.secondary),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AuroraButton(
              isDestructiveAction: true,
              onPressed: signOut,
              child: Text(w.signOut),
            ),
          ),
        ],
      ),
    );
    final prefs = _Section(
      title: w.preferences,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          AuroraField(
            labelText: w.appearance,
            mergeSemantics: false,
            child: AuroraSegmentedButton<Appearance>(
              expanded: true,
              semanticLabel: w.appearance,
              segments: [
                for (final a in Appearance.values)
                  AuroraSegment(value: a, label: w.appearanceName(a)),
              ],
              value: p.appearance,
              onChanged: (v) => p.update(() => p.appearance = v),
            ),
          ),
          AuroraField(
            labelText: w.textSize,
            mergeSemantics: false,
            child: AuroraSegmentedButton<double>(
              expanded: true,
              semanticLabel: w.textSize,
              segments: [
                for (final n in const [0.0, 1.0, 1.5, 2.0])
                  AuroraSegment(
                    value: n,
                    label: n == 0 ? w.system : w.percent(n),
                  ),
              ],
              value: p.scale ?? 0,
              onChanged: (v) => p.update(() => p.scale = v == 0 ? null : v),
            ),
          ),
          AuroraSelect<StintLanguage>(
            labelText: w.languageLabel,
            items: [
              for (final l in StintLanguage.values)
                AuroraSelectItem(value: l, label: l.nativeName),
            ],
            value: p.language,
            onChanged: (v) => p.update(() => p.language = v),
          ),
        ],
      ),
    );
    final target = _Section(
      title: w.weekTarget,
      aside: w.duration(p.weekTarget),
      child: AuroraSlider(
        value: p.weekTarget / 60,
        min: 5,
        max: 60,
        divisions: 55,
        label: w.duration(p.weekTarget),
        semanticLabel: w.weekTarget,
        onChanged: (hours) =>
            p.update(() => p.weekTarget = (hours * 60).round()),
      ),
    );
    final about = _Section(
      title: w.about,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          Text(
            w.aboutDetail,
            style: type.body.copyWith(color: theme.colors.inkMuted),
          ),
          AuroraButton(onPressed: takeTour, child: Text(w.takeTour)),
        ],
      ),
    );
    final shortcuts = _Section(
      title: w.commands,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          for (final (label, key) in [
            (w.findCommand, LogicalKeyboardKey.keyK),
            (w.save, LogicalKeyboardKey.keyS),
          ])
            RawBesideOrUnder(
              spacing: 12,
              underSpacing: 6,
              end: AuroraKbd(stintShortcut(context, key)),
              child: Text(label, style: type.body),
            ),
        ],
      ),
    );
    // Not in a phone's bar: it opens from Today, and goes back there.
    final page = screen(
      w.settings,
      actions: [command],
      head: phone
          ? _PageHead(
              title: w.settings,
              pushed: true,
              onClose: () => go(Place.today),
              end: command,
            )
          : null,
      (width) {
        Widget column(List<Widget> sections) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
          children: sections,
        );
        // A phone has no keyboard to press the shortcuts on.
        if (width < 760 * em) {
          return column([prefs, target, account, if (!phone) shortcuts, about]);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _gap,
          children: [
            Expanded(child: column([prefs, target])),
            Expanded(child: column([account, shortcuts, about])),
          ],
        );
      },
    );
    if (!phone) return page;
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) go(Place.today);
      },
      child: page,
    );
  }
}
