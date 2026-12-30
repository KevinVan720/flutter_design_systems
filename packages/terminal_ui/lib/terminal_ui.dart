/// Terminal, a design system that looks like a text terminal: one monospace font, and everything on a grid of
/// characters.
///
/// Begin with [TermApp], or put a [TermHost] into the `builder` of another app. [TermThemeData] is the theme, and
/// [TermThemeData.fromPalette] makes one with a palette of your own. For components of your own, import
/// `terminal_parts.dart` too.
library;

export 'package:flutter/services.dart'
    show
        SmartDashesType,
        SmartQuotesType,
        TextCapitalization,
        TextInputAction,
        TextInputType;
export 'package:flutter/widgets.dart';

export 'src/terminal.dart';
