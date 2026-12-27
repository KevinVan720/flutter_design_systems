import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReadCaptions extends StatefulWidget {
  const ReadCaptions({super.key});

  @override
  State<ReadCaptions> createState() => _ReadCaptionsState();
}

class _ReadCaptionsState extends State<ReadCaptions> {
  static const words =
      'The ferry leaves from pier four at ten past six. '
      'Please have your ticket ready, and keep to the left on the stairs.';
  Timer? speaker;
  int come = 0;

  void listen() {
    speaker?.cancel();
    setState(() => come = 0);
    speaker = Timer.periodic(const Duration(milliseconds: 160), (speaker) {
      setState(() => come = min(come + 6, words.length));
      if (come == words.length) speaker.cancel();
    });
  }

  @override
  void dispose() {
    speaker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          GlassArrivingText(
            words.substring(0, come),
            done: come == words.length,
          ),
          GlassButton(
            onPressed: listen,
            child: Text(come == 0 ? 'Listen' : 'Listen again'),
          ),
        ],
      ),
    ),
  );
}
