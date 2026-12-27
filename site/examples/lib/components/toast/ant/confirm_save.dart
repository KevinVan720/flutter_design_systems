import 'package:ant_design_ui/ant_design_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => Center(
    child: Builder(
      builder: (context) => AntButton(
        onPressed: () =>
            showAntMessage(context, Text('Revision ${++revision} saved')),
        child: const Text('Save draft'),
      ),
    ),
  );
}
