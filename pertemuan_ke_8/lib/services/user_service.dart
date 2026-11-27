import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import 'storage_service.dart';

class UserService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String fileName = 'users.json';

  // Mendapatkan file users.json (Khusus Mobile/Desktop)
  static Future<File?> getLocalFile() async {
    return await StorageService.getLocalFile(fileName);
  }

  // Mendapatkan path lengkap file JSON / Web storage
  static Future<String> getJsonFilePath() async {
    return await StorageService.getStoragePath(fileName);
  }

  // Membaca semua data dari file / storage lokal
  static Future<List<dynamic>> _readJsonFile() async {
    var data = await StorageService.readJson(fileName);

    if (data == null || data.isEmpty) {
      List<dynamic> initialData = [];
      if (!kIsWeb) {
        try {
          final response = await http
              .get(Uri.parse('$baseUrl/users'))
              .timeout(const Duration(seconds: 5));

          if (response.statusCode == 200) {
            initialData = jsonDecode(response.body);
          }
        } catch (_) {
          initialData = _defaultUsers;
        }
      }

      if (initialData.isEmpty) {
        initialData = _defaultUsers;
      }

      data = initialData;
      await StorageService.writeJson(fileName, data);
    }

    return data;
  }

  // Menyimpan seluruh list data kembali ke file / storage
  static Future<void> _writeJsonFile(List<dynamic> users) async {
    await StorageService.writeJson(fileName, users);
  }

  // GET: Mengambil semua pengguna (sebagai List<User>)
  static Future<List<User>> getUsers() async {
    await Future.delayed(const Duration(milliseconds: 250));
    final rawList = await _readJsonFile();
    return rawList.map((json) => User.fromJson(json)).toList();
  }

  // GET: Mengambil semua pengguna dalam format JSON Raw
  static Future<List<dynamic>> getUsersRaw() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return await _readJsonFile();
  }

  // GET: Mengambil detail pengguna berdasarkan ID
  static Future<User> getUser(int id) async {
    await Future.delayed(const Duration(milliseconds: 250));
    final users = await _readJsonFile();

    final userJson = users.firstWhere(
      (element) => (element['id'] is int ? element['id'] : int.tryParse(element['id'].toString())) == id,
      orElse: () => null,
    );

    if (userJson != null) {
      return User.fromJson(Map<String, dynamic>.from(userJson));
    }

    throw Exception('Data pengguna dengan ID $id tidak ditemukan');
  }

  // GET: Mengambil detail pengguna dalam format JSON Map
  static Future<Map<String, dynamic>> getUserRaw(int id) async {
    final user = await getUser(id);
    return user.toJson();
  }

  // POST: Menambahkan pengguna baru berdasarkan ID dari NIM (Formula: 1000 + N)
  static Future<User> createUser(
    String name,
    String email, {
    int n = 345,
    String city = 'Indonesia',
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final users = await _readJsonFile();

    // Formula ID User = 1000 + N
    int userId = 1000 + n;

    final index = users.indexWhere((element) =>
        (element['id'] is int ? element['id'] : int.tryParse(element['id'].toString())) == userId);

    final newUserJson = {
      'id': userId,
      'name': name,
      'email': email,
      'city': city,
      'address': {
        'city': city,
      },
    };

    if (index != -1) {
      users[index] = newUserJson;
    } else {
      users.add(newUserJson);
    }

    await _writeJsonFile(users);
    return User.fromJson(newUserJson);
  }

  // PUT: Memperbarui nama dan email User
  static Future<User> updateUser(
    int id,
    String name,
    String email,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final users = await _readJsonFile();

    final index = users.indexWhere((element) =>
        (element['id'] is int ? element['id'] : int.tryParse(element['id'].toString())) == id);

    if (index == -1) {
      throw Exception('Gagal memperbarui pengguna: ID $id tidak ditemukan');
    }

    final existing = Map<String, dynamic>.from(users[index]);
    existing['name'] = name;
    existing['email'] = email;

    users[index] = existing;
    await _writeJsonFile(users);

    return User.fromJson(existing);
  }

  // PATCH: Memperbarui nama User dengan menambahkan teks "- Flutter Developer"
  static Future<User> patchUser(
    int id, [
    String? newName,
  ]) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final users = await _readJsonFile();

    final index = users.indexWhere((element) =>
        (element['id'] is int ? element['id'] : int.tryParse(element['id'].toString())) == id);

    if (index == -1) {
      throw Exception('Gagal mengubah nama pengguna: ID $id tidak ditemukan');
    }

    final existing = Map<String, dynamic>.from(users[index]);
    String baseName = newName ?? existing['name']?.toString() ?? '';

    if (!baseName.endsWith('- Flutter Developer')) {
      baseName = '$baseName - Flutter Developer';
    }

    existing['name'] = baseName;

    users[index] = existing;
    await _writeJsonFile(users);

    return User.fromJson(existing);
  }

  // DELETE: Menghapus pengguna berdasarkan ID
  static Future<bool> deleteUser(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final users = await _readJsonFile();

    final index = users.indexWhere((element) =>
        (element['id'] is int ? element['id'] : int.tryParse(element['id'].toString())) == id);

    if (index == -1) {
      return false;
    }

    users.removeAt(index);
    await _writeJsonFile(users);

    return true;
  }

  // Reset data ke default
  static Future<void> resetToDefault() async {
    await StorageService.deleteStorage(fileName);
    await _readJsonFile();
  }

  static final List<Map<String, dynamic>> _defaultUsers = [
    {
      'id': 1,
      'name': 'Leanne Graham',
      'email': 'Sincere@april.biz',
      'address': {'city': 'Gwenborough'},
      'city': 'Gwenborough',
    },
    {
      'id': 2,
      'name': 'Ervin Howell',
      'email': 'Shanna@melissa.tv',
      'address': {'city': 'Wisokyburgh'},
      'city': 'Wisokyburgh',
    },
    {
      'id': 3,
      'name': 'Clementine Bauch',
      'email': 'Nathan@yesenia.net',
      'address': {'city': 'McKenziehaven'},
      'city': 'McKenziehaven',
    },
    {
      'id': 4,
      'name': 'Patricia Lebsack',
      'email': 'Julianne.OConner@kory.org',
      'address': {'city': 'South Elvis'},
      'city': 'South Elvis',
    },
    {
      'id': 5,
      'name': 'Chelsey Dietrich',
      'email': 'Lucio_Hettinger@annie.ca',
      'address': {'city': 'Roscoeview'},
      'city': 'Roscoeview',
    },
    {
      'id': 1345, // ID User dengan NIM 345 (1000 + 345)
      'name': 'User NIM 345',
      'email': 'user345@praktikum.ac.id',
      'address': {'city': 'Jakarta'},
      'city': 'Jakarta',
    },
  ];
}
