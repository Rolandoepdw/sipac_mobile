import 'package:flutter/material.dart';
import 'package:rive/rive.dart';

/// Called once the Rive asset and its controller are ready.
typedef RiveControllerReady = void Function(RiveWidgetController controller);

/// Loads a Rive asset with the 0.14+ runtime and exposes its controller.
///
/// Rive 0.14 removed `RiveAnimation.asset` and its `onInit` callback. This
/// widget owns the [FileLoader], selects the requested artboard/state machine,
/// and forwards the controller so callers can drive state-machine inputs.
class RiveAssetView extends StatefulWidget {
  const RiveAssetView({
    super.key,
    required this.asset,
    this.artboard,
    this.stateMachine,
    this.onReady,
  });

  final String asset;
  final String? artboard;
  final String? stateMachine;
  final RiveControllerReady? onReady;

  @override
  State<RiveAssetView> createState() => _RiveAssetViewState();
}

class _RiveAssetViewState extends State<RiveAssetView> {
  late final FileLoader _fileLoader;

  @override
  void initState() {
    super.initState();
    _fileLoader = FileLoader.fromAsset(widget.asset, riveFactory: Factory.rive);
  }

  @override
  void dispose() {
    _fileLoader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RiveWidgetBuilder(
      fileLoader: _fileLoader,
      artboardSelector: widget.artboard == null
          ? const ArtboardDefault()
          : ArtboardSelector.byName(widget.artboard!),
      stateMachineSelector: widget.stateMachine == null
          ? const StateMachineDefault()
          : StateMachineSelector.byName(widget.stateMachine!),
      onLoaded: (state) => widget.onReady?.call(state.controller),
      builder: (context, state) => switch (state) {
        RiveLoaded() => RiveWidget(controller: state.controller),
        RiveLoading() || RiveFailed() => const SizedBox.shrink(),
      },
    );
  }
}
