import 'package:flutter/material.dart';
import 'package:sipac_mobile_4/core/presentation/components/rive_asset_view.dart';
import 'package:sipac_mobile_4/core/presentation/pages/home/widgets/animated_bar.dart';
import 'package:sipac_mobile_4/core/utils/menu_model.dart';

class BtmNavItem extends StatelessWidget {
  const BtmNavItem(
      {super.key,
      required this.navBar,
      required this.press,
      required this.riveOnInit,
      required this.selectedNav});

  final Menu navBar;
  final VoidCallback press;
  final RiveControllerReady riveOnInit;
  final Menu selectedNav;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: press,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBar(isActive: selectedNav == navBar),
          SizedBox(
            height: 36,
            width: 36,
            child: Opacity(
              opacity: selectedNav == navBar ? 1 : 0.5,
              child: RiveAssetView(
                asset: navBar.rive.src,
                artboard: navBar.rive.artboard,
                stateMachine: navBar.rive.stateMachineName,
                onReady: riveOnInit,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
