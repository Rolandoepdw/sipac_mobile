import 'package:flutter/material.dart';
import 'package:sipac_mobile_4/core/presentation/components/rive_asset_view.dart';

class MenuBtn extends StatelessWidget {
  const MenuBtn({super.key, required this.press, required this.riveOnInit});

  final VoidCallback press;
  final RiveControllerReady riveOnInit;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: GestureDetector(
        onTap: press,
        child: Container(
          margin: const EdgeInsets.only(left: 12),
          height: 34,
          width: 34,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                offset: Offset(0, 3),
                blurRadius: 8,
              ),
            ],
          ),
          child: RiveAssetView(
            asset: "assets/rive/menu_button.riv",
            onReady: riveOnInit,
          ),
        ),
      ),
    );
  }
}
