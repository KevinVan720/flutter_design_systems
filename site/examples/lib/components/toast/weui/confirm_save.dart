import 'package:we_design_ui/we_design_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => WeToaster(
    child: Center(
      child: Builder(
        builder: (context) => WeButton(
          onPressed: () => showWeToast(
            context,
            Text('Revision ${++revision} saved'),
            icon: const WeIcon(WeIcons.doneFilled),
          ),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
