import 'package:rive/rive.dart';

class RiveModel {
  final String src, artboard, stateMachineName;
  BooleanInput? status;

  RiveModel({
    required this.src,
    required this.artboard,
    required this.stateMachineName,
    this.status,
  });

  set setStatus(BooleanInput state) {
    status = state;
  }
}
