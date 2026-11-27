import 'dart:io';
import '../models/admin.dart';
import 'storage_service.dart';

class AdminService {
  static const String fileName = 'admins.json';

  // Mendapatkan file admins.json (Khusus Mobile/Desktop)
  static Future<File?> getLocalFile() async {
    return await StorageService.getLocalFile(fileName);
  }

  // Mendapatkan path lengkap file JSON / Web storage
  static Future<String> getJsonFilePath() async {
    return await StorageService.getStoragePath(fileName);
  }

  // Membaca seluruh data dari file / storage lokal
  static Future<List<dynamic>> _readJsonFile() async {
    var data = await StorageService.readJson(fileName);

    if (data == null || data.isEmpty) {
      data = _defaultAdmins;
      await StorageService.writeJson(fileName, data);
    }

    return data;
  }

  // Menyimpan data kembali ke storage
  static Future<void> _writeJsonFile(List<dynamic> admins) async {
    await StorageService.writeJson(fileName, admins);
  }

  // 1. getAdmins(): mengambil seluruh data Admin (mengembalikan List<Admin>)
  static Future<List<Admin>> getAdmins() async {
    await Future.delayed(const Duration(milliseconds: 250));
    final rawList = await _readJsonFile();
    return rawList.map((json) => Admin.fromJson(json)).toList();
  }

  // Mengambil data Admin dalam bentuk JSON List
  static Future<List<dynamic>> getAdminsRaw() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return await _readJsonFile();
  }

  // 2. getAdmin(id): mengambil satu data Admin berdasarkan ID
  static Future<Admin> getAdmin(int id) async {
    await Future.delayed(const Duration(milliseconds: 250));
    final admins = await _readJsonFile();

    final adminJson = admins.firstWhere(
      (element) =>
          (element['id'] is int
              ? element['id']
              : int.tryParse(element['id'].toString())) ==
          id,
      orElse: () => null,
    );

    if (adminJson != null) {
      return Admin.fromJson(Map<String, dynamic>.from(adminJson));
    }

    throw Exception('Data Admin dengan ID $id tidak ditemukan');
  }

  // Mengambil detail Admin dalam format JSON Map
  static Future<Map<String, dynamic>> getAdminRaw(int id) async {
    final admin = await getAdmin(id);
    return admin.toJson();
  }

  // 3. deleteAdmin(id): menghapus data Admin berdasarkan ID
  static Future<bool> deleteAdmin(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final admins = await _readJsonFile();

    final index = admins.indexWhere((element) =>
        (element['id'] is int
            ? element['id']
            : int.tryParse(element['id'].toString())) ==
        id);

    if (index == -1) {
      return false;
    }

    admins.removeAt(index);
    await _writeJsonFile(admins);

    return true;
  }

  // Method Tambahan: createAdmin(name, email, department, n) -> ID Admin: 2000 + N
  static Future<Admin> createAdmin({
    required String name,
    required String email,
    required String department,
    int n = 345,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final admins = await _readJsonFile();

    // ID Admin = 2000 + N
    int adminId = 2000 + n;

    final index = admins.indexWhere((element) =>
        (element['id'] is int
            ? element['id']
            : int.tryParse(element['id'].toString())) ==
        adminId);

    final newAdminJson = {
      'id': adminId,
      'name': name,
      'email': email,
      'department': department,
    };

    if (index != -1) {
      admins[index] = newAdminJson;
    } else {
      admins.add(newAdminJson);
    }

    await _writeJsonFile(admins);
    return Admin.fromJson(newAdminJson);
  }

  // Reset data ke default
  static Future<void> resetToDefault() async {
    await StorageService.deleteStorage(fileName);
    await _readJsonFile();
  }

  // Data default Admin (termasuk ID Admin 2345 untuk NIM 345)
  static final List<Map<String, dynamic>> _defaultAdmins = [
    {
      'id': 2345, // ID Admin (2000 + 345)
      'name': 'Super Admin (NIM 345)',
      'email': 'admin.nim345@praktikum.ac.id',
      'department': 'IT & System Security',
    },
    {
      'id': 2001,
      'name': 'Budi Santoso',
      'email': 'budi.admin@praktikum.ac.id',
      'department': 'Software Architecture',
    },
    {
      'id': 2002,
      'name': 'Siti Rahma',
      'email': 'siti.admin@praktikum.ac.id',
      'department': 'Database Administration',
    },
    {
      'id': 2003,
      'name': 'Ahmad Dahlan',
      'email': 'ahmad.admin@praktikum.ac.id',
      'department': 'Network Infrastructure',
    },
  ];
}
