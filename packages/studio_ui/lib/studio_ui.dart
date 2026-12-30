/// Studio: components that look like recording equipment, with brushed metal,
/// glass displays and buttons with a light. Light mode is a bright room, dark
/// mode a dim one.
///
/// Put [StudioHost] in the `builder:` of an app; it brings the theme, the
/// toasts and the background. Use [StudioTheme] for the theme alone. For
/// Studio's page transitions, give the app's `ThemeData`
/// [studioPageTransitions], or open pages with [StudioPage] and
/// [StudioSheetPage].
library;

export 'package:flutter/services.dart'
    show
        SmartDashesType,
        SmartQuotesType,
        TextCapitalization,
        TextInputAction,
        TextInputType;
export 'package:flutter/widgets.dart';

export 'src/studio.dart';
