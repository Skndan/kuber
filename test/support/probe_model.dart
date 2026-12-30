import 'package:kuber/core/command/command.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/base/base_state.dart';

class ProbeModel extends BaseModel {
  late final load = bindCommand(Command0<void>(() => guard(() async {})));
  int disposeCount = 0;
  int count = 0;

  void bump() {
    count++;
    notifyListeners();
  }

  @override
  void dispose() {
    disposeCount++;
    super.dispose();
  }
}

class ProbePage extends StatefulWidget {
  const ProbePage({super.key});

  @override
  State<ProbePage> createState() => _ProbePageState();
}

class _ProbePageState extends BaseState<ProbePage, ProbeModel> {
  @override
  Widget build(BuildContext context) {
    return Text('count:${model.count}', textDirection: TextDirection.ltr);
  }
}
