import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:password_manager/login_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  storage = FlutterSecureStorage();
  pinCode = (await storage.read(key: 'pin'));
  pinCode ??= '';
  runApp(MyApp());
}
late String? pinCode;
late FlutterSecureStorage storage;

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Менеджер паролей',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: pinCode != '' ? AuthPage(storage: storage, pinCode: pinCode!,) : RegPage(storage: storage,),
    );
  }
}


