import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  // Simpan data JSON (List atau Map) ke storage yang sesuai platform
  static Future<void> writeJson(String fileName, List<dynamic> data) async {
    final jsonString = const JsonEncoder.withIndent('  ').convert(data);

    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('storage_$fileName', jsonString);
    } else {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(jsonString);
    }
  }

  // Baca data JSON dari storage
  static Future<List<dynamic>?> readJson(String fileName) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString('storage_$fileName');
      if (jsonString != null && jsonString.isNotEmpty) {
        return jsonDecode(jsonString) as List<dynamic>;
      }
      return null;
    } else {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName');
      if (await file.exists()) {
        final jsonString = await file.readAsString();
        return jsonDecode(jsonString) as List<dynamic>;
      }
      return null;
    }
  }

  // Hapus data storage / reset
  static Future<void> deleteStorage(String fileName) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('storage_$fileName');
    } else {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName');
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  // Mendapatkan deskripsi path penyimpanan sesuai platform (Web / Mobile / Desktop)
  static Future<String> getStoragePath(String fileName) async {
    if (kIsWeb) {
      return 'Browser Storage (IndexedDB / localStorage: $fileName)';
    } else {
      final directory = await getApplicationDocumentsDirectory();
      return '${directory.path}/$fileName';
    }
  }

  // Mendapatkan File lokal (Khusus Mobile/Desktop)
  static Future<File?> getLocalFile(String fileName) async {
    if (kIsWeb) {
      return null;
    }
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$fileName');
  }
}
