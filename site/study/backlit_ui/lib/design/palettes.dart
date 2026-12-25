import 'package:backlit_ui/backlit_ui.dart';

/// The pairs of lamps an app can have, the first the look's own.
const backlitPalettes = <({String id, String label, BacklitLamps lamps})>[
  (id: 'daylight', label: 'Daylight', lamps: BacklitLamps.daylight),
  (id: 'ember', label: 'Ember', lamps: BacklitLamps.ember),
  (id: 'reef', label: 'Reef', lamps: BacklitLamps.reef),
  (id: 'moon', label: 'Moon', lamps: BacklitLamps.moon),
];
