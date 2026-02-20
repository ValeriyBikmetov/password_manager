import 'dart:io';
import 'package:file_selector/file_selector.dart';

class Service {
  late String name;
  late String login;
  late String pwd;
  @override
  String toString() {
    return name;
  }

  Service copyWidth({String? name, String? login, String? pwd}) {
    return Service(
      name: name?? this.name,
      login: login?? this.login,
      pwd: pwd?? this.pwd
    );
  }
  
  Service({required this.name, required this.login, required this.pwd});
  
  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      name: json['name'],
      login: json['login'],
      pwd: json['pwd']
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'login': login,
      'pwd': pwd,
    };
  }

  bool isEqual(Service other) {
    if(other.name == name &&
      other.login == login &&
      other.pwd == pwd) {
        return true;
    } else {
        return false;
    }
  }
}


String checkExtention(String nameFile, String ext) {
    int dot = nameFile.lastIndexOf('.');
    if(dot > 0) {
      String nowExt = nameFile.substring(dot + 1);
      if(nowExt == ext) {
        return nameFile;
      } else {
        String name = nameFile.substring(0, dot);
        return name += ('.$ext');
      }
    } else {
      return nameFile + ('.$ext');
    }
  }

  Future<String?> saveSingleFile(String name) async {
  final FileSaveLocation? result = await getSaveLocation(
    suggestedName: name,);
  if (result == null) {
    return null;
  } else {
    return result.path;
  }
}

void exportToText(String nameFile, List<Service> services) async {
  String? name = await saveSingleFile(nameFile);
  if (name == null) return;
  StringBuffer buffer = StringBuffer();
  for(int i = 0; i < services.length; i++) {
    String s = services[i].name;
    buffer.writeln(s);
    s = services[i].login;
    buffer.writeln(s);
    s = services[i].pwd;
    buffer.writeln(s);
    buffer.writeln('***************************************');
  }
  final File file = File(name);
  file.writeAsString(buffer.toString());
}

Future<List<Service>?> importFromText(int lenRecords) async {
  final String? nameFile = await openSingleFile('text', 'txt');
  if(nameFile == null) {
    return null;
  }
  final File file = File(nameFile);
  List<Service> lstService = [];
  var lines = await file.readAsLines();
  for (int i = 0; i < lines.length; i += lenRecords) {
    Service service = Service(name: '', login: '', pwd: '');
    for(int j = 0; j < lenRecords; j++) {
      int index = i + j;
      switch(j) {
        case 0: service.name = lines[index];
        case 1: service.login = lines[index];
        case 2: service.pwd = lines[index];
      }
    }
    lstService.add(service);
  }
  return lstService;
}

Future<String?> openSingleFile(String label, String ext) async {
  final XTypeGroup xType = XTypeGroup(label: label, extensions: [ext]);
  final XFile? file = await openFile(acceptedTypeGroups: [xType]);
  if(file != null) {
    return file.path;
  } else {
    return null;
  }
}
