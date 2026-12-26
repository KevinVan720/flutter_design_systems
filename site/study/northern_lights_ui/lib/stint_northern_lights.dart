import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_northern_lights/design/theme.dart';
import 'package:ui_core/ui_core.dart';

part 'src/workspace.dart';
part 'src/today.dart';
part 'src/tasks.dart';
part 'src/projects.dart';
part 'src/time.dart';
part 'src/assistant.dart';
part 'src/report.dart';
part 'src/detail.dart';
part 'src/viewer.dart';
part 'src/settings.dart';

/// Opens the standalone app and the documentation site's embed with the
/// look's bundled face.
Future<Widget> openStintNorthernLights(StintLaunch launch) async {
  await auroraLoadFonts();
  return StintNorthernLights(launch: launch);
}

class StintNorthernLights extends StatefulWidget {
  const StintNorthernLights({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });

  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintNorthernLights> createState() => _StintNorthernLightsState();
}

class _StintNorthernLightsState extends State<StintNorthernLights> {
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
        child: AuroraApp(
          theme: _calmed(
            siteTheme(settings.preset, settings.accent, Brightness.light),
          ),
          darkTheme: _calmed(
            siteTheme(settings.preset, settings.accent, Brightness.dark),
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

// A workspace has many switches in view at once: the small ones keep only the
// line on their edge, and the colours are for the place, the row in hand and
// what runs.
AuroraThemeData _calmed(AuroraThemeData theme) {
  final line = AuroraEffects.line.asStyle();
  return theme.copyWith(
    tabStyle: line,
    segmentedStyle: line,
    // A chosen chip has its tick.
    chipStyle: AuroraEffects.plain.asStyle(),
    stepStyle: line,
  );
}

// Whether nothing here has light: the app's own choice, or a reader who asks
// for more contrast.
bool _unlit(BuildContext context) =>
    AuroraTheme.of(context).effects.light == 0 ||
    MediaQuery.highContrastOf(context);

bool _touch(BuildContext context) =>
    RawTapTargets.of(context).inputOn() == RawInput.touch;

// A button in one row with a field is as tall as the field.
AuroraStyle _besideField(BuildContext context) => AuroraStyle(
  minimumSize: WidgetStatePropertyAll(Size(44, _touch(context) ? 46 : 42)),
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
