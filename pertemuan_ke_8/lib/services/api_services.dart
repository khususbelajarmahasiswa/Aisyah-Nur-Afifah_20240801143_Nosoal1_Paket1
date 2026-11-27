import 'dart:io';
import '../models/user_model.dart';
import 'user_service.dart';

class ApiService {
  static Future<File?> getLocalFile() => UserService.getLocalFile();
  static Future<String> getJsonFilePath() => UserService.getJsonFilePath();
  static Future<List<dynamic>> getUsers() => UserService.getUsersRaw();
  static Future<List<User>> getUsersList() => UserService.getUsers();
  static Future<Map<String, dynamic>> getUser(int id) => UserService.getUserRaw(id);
  static Future<User> getUserModel(int id) => UserService.getUser(id);

  static Future<Map<String, dynamic>> createUser(
    String name,
    String email, {
    int n = 345,
  }) async {
    final user = await UserService.createUser(name, email, n: n);
    return user.toJson();
  }

  static Future<Map<String, dynamic>> updateUser(
    int id,
    String name,
    String email,
  ) async {
    final user = await UserService.updateUser(id, name, email);
    return user.toJson();
  }

  static Future<Map<String, dynamic>> patchUser(
    int id,
    String name,
  ) async {
    final user = await UserService.patchUser(id, name);
    return user.toJson();
  }

  static Future<bool> deleteUser(int id) => UserService.deleteUser(id);
  static Future<void> resetToDefault() => UserService.resetToDefault();
}
