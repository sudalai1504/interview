import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:convert';
import '../services/UserApi.dart';
import '../models/User.dart';


class UserProvider extends ChangeNotifier {
  final ApiService api = ApiService();
  List<UserModel> users = [];
  bool isLoading = false;

  static const _key = "local_users";

  Future<void> loadLocalUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(_key);
    if (str != null) {
      final List data = json.decode(str);
      users = data.map((e) => UserModel.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveLocalUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final data =
    json.encode(users.map((e) => e.toJson()).toList());
    await prefs.setString(_key, data);
  }

  Future<void> fetchUsers() async {
    if (users.isNotEmpty) return;
    isLoading = true;
    notifyListeners();

    final data = await api.fetchUsers();
    users = data.map<UserModel>((e) {
      return UserModel(
        id: e["id"],
        name: e["name"],
        email: e["email"],
        phone: e["phone"],
      );
    }).toList();

    isLoading = false;
    notifyListeners();
  }

  /// ➕ ADD
  Future<void> addUser({
    required String name,
    required String email,
    required String phone,
    required File image,
  }) async {
    final dir = await getApplicationDocumentsDirectory();
    final fileName =
        "user_${DateTime.now().millisecondsSinceEpoch}${p.extension(image.path)}";
    final savedImage =
    await image.copy("${dir.path}/$fileName");

    users.insert(
      0,
      UserModel(
        id: DateTime.now().millisecondsSinceEpoch,
        name: name,
        email: email,
        phone: phone,
        imagePath: savedImage.path,
      ),
    );

    await _saveLocalUsers();
    notifyListeners();
  }


  Future<void> updateUser({
    required int id,
    required String name,
    required String email,
    required String phone,
    File? image,
  }) async {
    final index = users.indexWhere((u) => u.id == id);
    if (index == -1) return;

    String? imagePath = users[index].imagePath;

    if (image != null) {
      final dir = await getApplicationDocumentsDirectory();
      final fileName =
          "user_${DateTime.now().millisecondsSinceEpoch}${p.extension(image.path)}";
      final savedImage =
      await image.copy("${dir.path}/$fileName");
      imagePath = savedImage.path;
    }

    users[index] = UserModel(
      id: id,
      name: name,
      email: email,
      phone: phone,
      imagePath: imagePath,
    );

    await _saveLocalUsers();
    notifyListeners();
  }


  Future<void> deleteUser(int id) async {
    final index = users.indexWhere((u) => u.id == id);
    if (index == -1) return;

    // delete image file
    final imgPath = users[index].imagePath;
    if (imgPath != null) {
      final file = File(imgPath);
      if (await file.exists()) {
        await file.delete();
      }
    }

    users.removeAt(index);
    await _saveLocalUsers();
    notifyListeners();
  }
}
