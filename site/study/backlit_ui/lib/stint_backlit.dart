import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:backlit_ui/backlit_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_backlit/design/theme.dart';
import 'package:ui_core/ui_core.dart';

part 'src/workspace.dart';
part 'src/assistant.dart';
part 'src/today.dart';
part 'src/tasks.dart';
part 'src/projects.dart';
part 'src/time.dart';
part 'src/report.dart';
part 'src/detail.dart';
part 'src/viewer.dart';
part 'src/settings.dart';

/// Opens the standalone app and the documentation site's embed with the
/// look's bundled face.
Future<Widget> openStintBacklit(StintLaunch launch) async {
  await backlitLoadFonts();
  return StintBacklit(launch: launch);
}

class StintBacklit extends StatefulWidget {
  const StintBacklit({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });

  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintBacklit> createState() => _StintBacklitState();
}

class _StintBacklitState extends State<StintBacklit> {
  late final model = StintController(
    widget.repository ?? widget.launch.createRepository(),
    launch: widget.launch,
    palettes: _palettes,
  )..refresh();
  final workspace = GlobalKey<_WorkspaceState>();

  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model.settings,
    builder: (context, _) {
      final settings = model.settings;
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(
          // Stint writes its times on the 24-hour clock.
          alwaysUse24HourFormat: true,
          textScaler: settings.scale == null
              ? MediaQuery.textScalerOf(context)
              : TextScaler.linear(settings.scale!),
        ),
        child: BacklitApp(
          theme: siteTheme(settings.preset, settings.accent, Brightness.light),
          darkTheme: siteTheme(
            settings.preset,
            settings.accent,
            Brightness.dark,
          ),
          brightness: switch (settings.appearance) {
            Appearance.system => null,
            Appearance.light => Brightness.light,
            Appearance.dark => Brightness.dark,
          },
          title: 'Stint',
          debugShowCheckedModeBanner: false,
          locale: settings.language.locale,
          supportedLocales: StintLanguage.locales,
          home: _Workspace(key: workspace, model: model),
          builder: (context, child) => StintTapTargets(
            settings: settings,
            child: RawCommandShortcut(
              onOpen: () => workspace.currentState?.palette(),
              child: CallbackShortcuts(
                bindings: {
                  for (final meta in [false, true])
                    SingleActivator(
                      LogicalKeyboardKey.keyS,
                      meta: meta,
                      control: !meta,
                    ): () =>
                        workspace.currentState?.save(),
                },
                child: child!,
              ),
            ),
          ),
        ),
      );
    },
  );
}

bool _touch(BuildContext context) =>
    RawTapTargets.of(context).inputOn() == RawInput.touch;

// How tall a button and a field are.
double _besideHeight(BuildContext context) {
  final body = BacklitTheme.of(context).textTheme.body;
  final line = body.fontSize! * body.height!;
  return (_touch(context) ? 46 : 42) +
      MediaQuery.textScalerOf(context).scale(line) -
      line;
}

// A button in one row with a field is as tall as the field.
BacklitStyle _besideField(BuildContext context) => BacklitStyle(
  minimumSize: WidgetStatePropertyAll(Size(44, _besideHeight(context))),
);

class _Workspace extends StatefulWidget {
  const _Workspace({super.key, required this.model});
  final StintController model;
  @override
  State<_Workspace> createState() => _WorkspaceState();
}

final _palettes = [
  for (final palette in sitePalettes)
    StintPalette(palette.id, palette.swatches.first, label: palette.label),
];
