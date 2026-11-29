import 'package:rive/rive.dart';

class RiveUtils {
  /// Returns the legacy "active" boolean input of the selected state machine.
  static BooleanInput? getRiveInput(RiveWidgetController controller) {
    return controller.stateMachine.boolean("active");
  }

  static void chnageSMIBoolState(BooleanInput input) {
    input.value = true;
    Future<void>.delayed(
      const Duration(seconds: 1),
      () {
        input.value = false;
      },
    );
  }
}
