import 'package:backlit_ui/backlit_ui.dart';
import 'package:stint_backlit/stint_backlit.dart';

import '../../stint_core/test/support/containers.dart';

/// Backlit's containers are its panels. None may stand on another; a
/// field's well is a control, not a container.
void main() => checkContainers(
  look: 'Backlit',
  app: (launch, repository) =>
      StintBacklit(launch: launch, repository: repository),
  kind: (widget) => widget is BacklitCard ? 'panel' : null,
);
