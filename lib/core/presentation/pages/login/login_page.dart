import 'package:flutter/material.dart';
import 'package:sipac_mobile_4/core/demo/demo_data_seeder.dart';
import 'package:sipac_mobile_4/core/data/entities/credential.dart';
import 'package:sipac_mobile_4/core/data/user_preferences.dart';
import 'package:sipac_mobile_4/core/domain/use_case.dart';
import 'package:sipac_mobile_4/core/presentation/components/my_text_form_field.dart';
import 'package:sipac_mobile_4/core/presentation/components/server_input.dart';
import 'package:sipac_mobile_4/core/styles/colors.dart';
import 'package:sipac_mobile_4/core/styles/constants.dart';
import 'package:sipac_mobile_4/core/styles/decoration.dart';
import 'package:sipac_mobile_4/core/utils/validators.dart';

import '../../../styles/text_styles.dart';
import '../../components/elegent_notification_manager.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formLoginKey = GlobalKey<FormState>();
  late TextEditingController _userController;
  final TextEditingController _passwordController = TextEditingController();
  late TextEditingController _serverController;

  @override
  void initState() {
    super.initState();

    final preferences = UserPreferences();
    final credential = tryCredentialFromJson(preferences.userData);

    _userController = TextEditingController()..text = credential?.name ?? '';
    _serverController = TextEditingController()..text = preferences.server;
  }

  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: primaryColor,
      body: Stack(children: [
        _buildBackground(screenSize),
        _buildLoginForm(screenSize)
      ]),
      floatingActionButton: FloatingActionButton(
        child: const Icon(
          Icons.dns_rounded,
        ),
        onPressed: () async {
          return await showDialog(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext context) {
              return ServerInput(_serverController);
            },
          );
        },
      ),
    );
  }

  Widget _buildLoginForm(Size screenSize) {
    return Form(
        key: _formLoginKey,
        child: SingleChildScrollView(
            child: Center(
                child: Column(children: [
          SizedBox(height: screenSize.height * 0.3),
          Container(
              padding: const EdgeInsets.all(highPadding),
              width: 300,
              decoration: containerDecorationS,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Iniciar', style: h1PrimaryC),
                    const SizedBox(height: mediumPadding),
                    _buildUserField(),
                    _buildPasswordField(),
                    const SizedBox(height: lowPadding),
                    _buildRegisterButton()
                  ]))
        ]))));
  }

  Widget _buildUserField() {
    return MyTextFormField.name(
        _userController,
        'Usuario',
        TextCapitalization.words,
        TextInputType.name,
        false,
        (value) => nameValidator(value, 'usuario'));
  }

  Widget _buildPasswordField() {
    return MyTextFormField.name(
        _passwordController,
        'Contraseña',
        TextCapitalization.none,
        TextInputType.name,
        true,
        (value) => passwordValidator(value, 'contraseña'));
  }

  Widget _buildRegisterButton() {
    return Center(
      child: Column(
        children: [
          SizedBox(
            width: 160,
            child: ElevatedButton(
                onPressed: () async {
                  if (!_formLoginKey.currentState!.validate()) {
                    return;
                  }

                  if (_serverController.text.trim().isEmpty) {
                    errorNotification(context, 'Verifique el servidor');
                    return;
                  }

                  final statusCode = await UseCase.login(
                    _serverController.text,
                    _userController.text,
                    _passwordController.text,
                  );

                  if (!mounted) return;

                  if (statusCode == 200) {
                    Navigator.pushNamed(context, 'entryPoint');
                  } else {
                    errorNotification(context, 'Verifique sus datos');
                  }
                },
                child: const Text('Acceder')),
          ),
          TextButton.icon(
            key: const Key('demo_login_button'),
            onPressed: _openDemo,
            icon: const Icon(Icons.play_circle_outline, size: 18),
            label: const Text('Probar demo'),
            style: TextButton.styleFrom(foregroundColor: primaryColor),
          ),
        ],
      ),
    );
  }

  Future<void> _openDemo() async {
    try {
      await DemoDataSeeder.seed(context);
      if (!mounted) return;
      Navigator.pushNamed(context, 'entryPoint');
    } catch (_) {
      if (!mounted) return;
      errorNotification(context, 'No se pudo cargar la demo');
    }
  }

  Widget _buildBackground(Size screenSize) {
    //background circles
    final circle = Container(
        height: 80,
        width: 80,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(80),
            gradient: const LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: [Colors.white10, Colors.white38])));

    return Stack(children: [
      //In order of appearance on the screen from left to right, top to bottom
      Positioned(top: -20, left: -10, child: circle),
      Positioned(top: -40, right: -30, child: circle),
      Positioned(top: 190, left: 70, child: circle),
      Positioned(top: 500, right: 10, child: circle),
      Positioned(bottom: -30, left: -40, child: circle),
      Positioned(bottom: -30, right: -10, child: circle),
      const Center(
          child: Column(
              //La columna con el icono y el texto
              children: [
            SizedBox(height: 60),
            ImageIcon(AssetImage('assets/xedro_logo.png'),
                color: Colors.white, size: 100)
          ]))
    ]);
  }
}
