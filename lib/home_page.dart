import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:password_manager/dialogs.dart';
import 'package:password_manager/tools.dart';

class HomePage extends StatefulWidget {
  final FlutterSecureStorage storage;
  const HomePage({super.key, required this.title, required this.storage});

  final String title;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Service> _listServices = [];
  int _selectedIndex = -1;
  String? binaryFileName; 

  Future<void> loadFromText() async {
    _listServices = (await importFromText(4))!;
    _listServices.sort((a, b) => a.name.compareTo(b.name));
    setState(() {});
    saveChangedData();
  }

  Future<void> loadData() async {
    String? jsonString = await widget.storage.read(key: 'data');
    if(jsonString != null) {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      _listServices = jsonList.map((json) => Service.fromJson(json)).toList();
      setState(() {});
    } 
  }

  Future<void> saveToText() async {
    String? name = await textInputDialog(context);
    name = checkExtention(name!, 'txt');
    exportToText(name, _listServices);
  }

  Future<void> saveToBin() async {
    if (_listServices.isNotEmpty) {
      final jsonString = jsonEncode(_listServices.map((value) => value.toJson()).toList());
      widget.storage.write(key: 'data', value: jsonString);
    } else {
      showAlertDialog(context, "Ошибка", "Нечего сохранять");
    }
  }

  bool checkCorrectionService(Service service) {
    if (service.name.isEmpty) {
      showAlertDialog(context, 'Ошибка', 'Нет наименования услуги');
      return false;
    }
    if (service.login.isEmpty) {
      showAlertDialog(context, 'Ошибка', 'Логин не может быть пустым');
      return false;
    }
    if (service.pwd.isEmpty) {
      showAlertDialog(context, 'Ошибка', 'Пароль не может быть пустым');
      return false;
    }
    return true;
  }

  Future<void> appendService() async {
    Service service = Service(name: '', login: '', pwd: '');

    bool result = await dialogNewChangeService(
      context,
      'Новые данные',
      service,
    );
    if (!result) return;
    if (!checkCorrectionService(service)) return;
    _listServices.add(service);
    saveChangedData();
    _listServices.sort((a, b) => a.name.compareTo(b.name));
    setState(() {});
  }

  void saveChangedData() async {
    bool save = await showOkCancelDialog(
      context,
      'Измененние данных',
      'Схранить?',
    );
    if (save) {
        saveToBin();
    }
  }

  Future<void> changeService(Service service) async {
    bool result = await dialogNewChangeService(
      context,
      'Изменить данные',
      service,
    );
    if (!result) return;
    if (!checkCorrectionService(service)) return;
    saveChangedData();
    setState(() {});
  }

  Future<void> deleteAllRecords() async {
    bool result = await showOkCancelDialog(
      context, 
      'Удаление', 
      "Будут безвозвратно удалены все записи!!!\nПерезапустите приложение после удаления",
    );
    if (!result) return;
    widget.storage.delete(key: 'data');
    _listServices.clear();
    setState(() {});
  }

  Future<void> deletePinCode() async {
    bool result = await showOkCancelDialog(
      context, 
      'Удаление', 
      "Пит-код будут удален безвозвратно!!!"
    );
    if (!result) return;
    widget.storage.delete(key: 'pin');
  }

  @override
  Widget build(BuildContext context) {
    if(_listServices.isEmpty) {
      loadData();
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: <Widget>[
          PopupMenuButton<int>(
            itemBuilder: (BuildContext context) => [
              // defines the options in the menu
              const PopupMenuItem(value: 1, child: Text('Загрузить данные')),
              const PopupMenuItem(
                value: 2,
                child: Text('Импорт из текстового файла'),
              ),
              const PopupMenuItem(
                value: 3,
                child: Text('Экспорт в текстовый файл'),
              ),
              const PopupMenuItem(value: 4, child: Text('Добавить')),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 5, child: Text('Удалить все записи')),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 6, child: Text('Удалить пин-код'),),
            ],
            onSelected: (value) {
              // handles the option menu item selection
              switch (value) {
                case 1:
                  loadData();
                case 2:
                  loadFromText();
                case 3:
                  saveToText();
                case 4:
                  appendService();
                case 5:
                  deleteAllRecords();
                case 6:
                  deletePinCode();
              }
            },
          ),
          SizedBox(width: 25),
        ],
      ),
      body: ListView.builder(
        itemCount: _listServices.length,
        itemBuilder: (BuildContext context, int index) {
          return ListTile(
            title: Text(
              _listServices[index].name,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w500,
              ),
            ),
            shape: RoundedRectangleBorder(
              side: BorderSide(width: 2),
              borderRadius: BorderRadius.circular(20),
            ),
            onTap: () {
              setState(() {
                // устанавливаем индекс выделенного элемента
                _selectedIndex = index;
              });
            },
            selected: index == _selectedIndex,
            selectedTileColor: Colors.limeAccent,
            trailing: PopupMenuButton(
              itemBuilder: (BuildContext context) => [
                // defines the options in the menu
                const PopupMenuItem(value: 1, child: Text('Копировать логин')),
                const PopupMenuItem(value: 2, child: Text('Копировать пароль')),
                const PopupMenuItem(value: 3, child: Text('Изменить')),
                const PopupMenuItem(value: 4, child: Text('Удалить')),
              ],
              onSelected: (value) {
                // handles the option menu item selection
                if (index != _selectedIndex) {
                      showAlertDialog(context, 'Ошибка', 'Строка не выбрана');
                      value = 0;
                }
                switch (value) {
                  case 1:
                      Clipboard.setData(
                        ClipboardData(text: _listServices[index].login),
                      );
                  case 2:
                      Clipboard.setData(
                        ClipboardData(text: _listServices[index].pwd),
                      );
                  case 3:
                    changeService(_listServices[_selectedIndex]);
                  case 4:
                    _listServices.removeAt(index);
                    saveChangedData();
                    setState(() {});
                }
              },
            ),
          );
        },
      ),
    );
  }
}
