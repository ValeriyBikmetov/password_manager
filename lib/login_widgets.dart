import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:password_manager/dialogs.dart';
import 'package:password_manager/home_page.dart';
import 'package:password_manager/main.dart';

class RegPage extends StatefulWidget {
  final FlutterSecureStorage storage;
  const RegPage({super.key, required this.storage});

  @override
  State<RegPage> createState() => _RegPageState();
}

class _RegPageState extends State<RegPage> {
  final firstController = TextEditingController();
  final secondController = TextEditingController();
  bool firstNotVisible = true;
  bool secondNotVisible = true;
  String firstPin = '';
  String secondPin = '';

  @override
  void initState() {
    super.initState();
    firstController.addListener(() {
      firstPin = firstController.text;
    });
    secondController.addListener(() {
      secondPin = secondController.text;
    });
  }

  @override
  void dispose() {
    firstController.dispose();
    secondController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          width: 300,
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(),
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 5),
              const Text('Придумайте пин-код для входа в приложение'),
              const SizedBox(height: 5),
              TextField(
                controller: firstController,
                obscureText: firstNotVisible,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Введите пин-код',
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        firstNotVisible = !firstNotVisible;
                      });
                    },
                    icon: const Icon(Icons.visibility),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              TextField(
                controller: secondController,
                obscureText: secondNotVisible,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Повторите пин-код',
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        secondNotVisible = !secondNotVisible;
                      });
                    },
                    icon: const Icon(Icons.visibility),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    label: const Text('CANCEL'),
                    onPressed: () {
                      if (Platform.isAndroid) {
                        SystemNavigator.pop();
                      } else {
                        exit(0);
                      }
                    },
                    icon: const Icon(Icons.cancel),
                  ),
                  OutlinedButton.icon(
                    label: const Text('Ok'),
                    onPressed: () async {
                      if (firstPin == secondPin) {
                        widget.storage.write(key: 'pin', value: firstPin);
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => HomePage(
                              title: 'Менеджер паролей',
                              storage: widget.storage,
                            ),
                          ),
                        );
                      } else {
                        showAlertDialog(context, "Ошибка", "Что то не так!");
                      }
                    },
                    icon: const Icon(Icons.check),
                  ),
                ],
              ),
              const SizedBox(height: 5),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthPage extends StatefulWidget {
  final FlutterSecureStorage storage;
  final String pinCode;
  const AuthPage({super.key, required this.storage, required this.pinCode});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final pinCodeController = TextEditingController();
  String curentPin = '';
  bool isNotVisible = true;
  int _countTry = 0;

  @override
  void initState() {
    super.initState();
    pinCodeController.addListener(() {
      curentPin = pinCodeController.text;
    });
  }

  @override
  void dispose() {
    pinCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(),
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 5),
              TextField(
                controller: pinCodeController,
                obscureText: isNotVisible,
                keyboardType: TextInputType.number,
                onSubmitted: (text) {handlerBtnOk(context);},
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Введите пин-код',
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        isNotVisible = !isNotVisible;
                      });
                    },
                    icon: const Icon(Icons.visibility),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    label: const Text('CANCEL'),
                    onPressed: () {
                      if(Platform.isAndroid) {
                        SystemNavigator.pop();
                      } else {
                        exit(0);
                      } 
                    },
                    icon: const Icon(Icons.cancel),
                  ),
                  OutlinedButton.icon(
                    label: const Text('Ok'),
                    onPressed: () {
                      handlerBtnOk(context);
                    }, 
                    icon: const Icon(Icons.check),
                  ),
                ],
              ),
              const SizedBox(height: 5),
            ],
          ),
        ),
      ),
    );
  }

  void handlerBtnOk(BuildContext context) {
    if(curentPin == widget.pinCode) {
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (context) => HomePage(
          title: "Менеджер паролей", 
          storage: widget.storage)
        )
      );
    } else {
      showAlertDialog(context, "Ошибка", "Что то не так!");
      _countTry++;
      if(_countTry > 3) {
        if(Platform.isAndroid) {
          SystemNavigator.pop();
        } else {
          exit(0);
        }
      }
    }
  }
}
