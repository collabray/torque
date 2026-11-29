import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _keyStorage = 'torque_data_v1';

  Future<Map<String, dynamic>> loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_keyStorage);
      if (jsonString != null && jsonString.isNotEmpty) {
        final decoded = json.decode(jsonString);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      }
    } catch (e) {
      // ignore and return empty
    }
    return {
      'machines': {},
      'jobs': {},
      'pm': {},
      'parts': {},
      'settings': {},
    };
  }

  Future<bool> saveData(Map<String, dynamic> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = json.encode(data);
      return await prefs.setString(_keyStorage, jsonString);
    } catch (e) {
      return false;
    }
  }
}
