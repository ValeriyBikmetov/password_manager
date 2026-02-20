import 'dart:math';
import 'package:flutter/material.dart';
import 'package:password_manager/tools.dart';

void showAlertDialog(BuildContext context, String title, String message) {
  Widget okButton = TextButton(
    child: Text("OK"),
    onPressed: () {
      Navigator.of(context).pop();
    },
  );

  AlertDialog alert = AlertDialog(
    title: Text(title),
    content: Text(message),
    actions: [okButton],
  );

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return alert;
    },
  );
}

Future<String?> textInputDialog(BuildContext context) async {
  String tex = '';
  bool ok = false;
  await showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text('Имя сохраняемого файла'),
        content: TextField(
          decoration: InputDecoration(hintText: "Имя файла"),
          onChanged: (value) {
            tex = value;
          },
          onSubmitted: (value) {
            tex = value;
            ok = true;
            Navigator.pop(context);
          },
        ),
        actions: <Widget>[
          OutlinedButton.icon(
            label: const Text('CANCEL'),
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(Icons.cancel),
          ),
          OutlinedButton.icon(
            label: const Text('OK'),
            onPressed: () {
              ok = true;
              Navigator.pop(context);
            },
            icon: const Icon(Icons.check),
          ),
        ],
      );
    },
  );
  if (!ok) return null;
  return tex;
}

// ignore: must_be_immutable
class MySecondPage extends StatefulWidget {
  Service service;
  final String title;
  MySecondPage({super.key, required this.service, required this.title});

  @override
  State<MySecondPage> createState() => _MySecondPageState();
}

class _MySecondPageState extends State<MySecondPage> {
  final pwdController = TextEditingController();
  bool isNotVisible = true;
  
  @override
  void initState() {
    super.initState();
    pwdController.text = widget.service.pwd;
    pwdController.addListener(() {
        widget.service.pwd = pwdController.text;
    });
  }

  @override
  void dispose() {
    pwdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const Text('Сервис'),
          TextFormField(
            initialValue: widget.service.name,
            onChanged: (value) {
              widget.service.name = value;
            },
            decoration: InputDecoration(border: OutlineInputBorder()),
          ),
          const SizedBox(height: 5),
          const Text('Логин'),
          TextFormField(
            initialValue: widget.service.login,
            onChanged: (value) {
              widget.service.login = value;
            },
            decoration: InputDecoration(border: OutlineInputBorder()),
          ),
          const SizedBox(height: 5),
          const Text('Пароль'),
          TextFormField(
            controller: pwdController,
            obscureText: isNotVisible,
            onChanged: (value) {
              widget.service.pwd = pwdController.text;
            },
            decoration: InputDecoration(
              border: OutlineInputBorder(),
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
          FilledButton(
            onPressed: () {
              pwdController.text = generatePassword();
            },
            child: const Text('Генерировать пароль'),
          ),
        ],
      ),
    );
  }
}

Future<bool> dialogNewChangeService(
  BuildContext context, String title, Service service) async {
  bool ok = false;
  Service copyService = service.copyWidth();
  await showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: MySecondPage(service: service, title: title),
        actions: <Widget>[
          OutlinedButton.icon(
            label: const Text('CANCEL'),
            onPressed: () {
              ok = checkChanged(service, copyService, false);
              Navigator.pop(context);
            },
            icon: const Icon(Icons.cancel),
          ),
          OutlinedButton.icon(
            label: const Text('OK'),
            onPressed: () {
              ok = checkChanged(service, copyService, true);
              Navigator.pop(context);
            },
            icon: const Icon(Icons.check),
          ),
        ],
      );
    },
  );
  return ok;
}

const String validChars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#%^&*";
const int lengthPwd = 15;

String generatePassword() {
    Random secureRandom = Random.secure();
    List<String> pwdChars = [];
    int lenSource = validChars.length;
    for(int i = 0; i < lengthPwd; i++) {
        int temp = secureRandom.nextInt(lenSource);
        pwdChars.add(validChars[temp]);
    }
    return pwdChars.join();
}

bool checkChanged(Service service, Service copy, bool ok) {
  if (ok) { // Нажата кнопка Ок
    if (service.isEqual(copy)) {
      return false; // Если данные не изменились, что-либо сохранять не имеет смысла
    } else {
      return true; // Надо сохранить изменения
    }
  } else {  // Нажата кнопка CANSEL
    // Восстанавливаем на всякий случай данные из копии
    service.name = copy.name;
    service.login = copy.login;
    service.pwd = copy.pwd;
    return false;  // Сохранять не надо
  }
}

Future<bool> showOkCancelDialog(BuildContext context, String title, String message) async {
   bool ok = false;
   await showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: <Widget>[
          OutlinedButton.icon(
            label: const Text('CANCEL'),
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(Icons.cancel),
          ),
          OutlinedButton.icon(
            label: const Text('OK'),
            onPressed: () {
              ok = true;
              Navigator.pop(context);
            },
            icon: const Icon(Icons.check),
          ),
        ],
      );
    },
  );
  return ok;
}

