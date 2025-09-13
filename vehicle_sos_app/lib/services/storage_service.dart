import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  StorageService._(); // private constructor
  static final instance = StorageService._();

  static const _contactsKey = 'emergency_contacts';
  static const _lastConnectedDeviceKey = 'last_connected_device';
  static const _userSettingsKey = 'user_settings';
  static const _sosHistoryKey = 'sos_history';

  // Emergency Contacts
  Future<void> saveContacts(List<Map<String, String>> contacts) async {
    final prefs = await SharedPreferences.getInstance();
    final contactsJson = jsonEncode(contacts);
    await prefs.setString(_contactsKey, contactsJson);
  }

  Future<List<Map<String, String>>> loadContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final contactsJson = prefs.getString(_contactsKey);
    if (contactsJson != null) {
      final contacts = jsonDecode(contactsJson) as List;
      return contacts.map((contact) => Map<String, String>.from(contact)).toList();
    }
    return [];
  }

  // Device Management
  Future<void> saveLastConnectedDevice(String deviceId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastConnectedDeviceKey, deviceId);
  }

  Future<String?> getLastConnectedDevice() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastConnectedDeviceKey);
  }

  // User Settings (NEW - Missing methods)
  Future<void> saveUserSettings(Map<String, dynamic> settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userSettingsKey, jsonEncode(settings));
  }

  Future<Map<String, dynamic>> getUserSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final settingsJson = prefs.getString(_userSettingsKey);
    if (settingsJson != null) {
      return Map<String, dynamic>.from(jsonDecode(settingsJson));
    }
    return {
      'autoConnect': true,
      'soundEnabled': true,
      'vibrationEnabled': true,
      'batteryOptimization': true,
      'darkMode': false,
      'emergencyTimeout': 10, // seconds
      'autoEmergencyCall': true,
      'gpsTracking': true,
      'fireDetection': true,
      'crashDetection': true,
      'voiceAlerts': false,
    };
  }

  // SOS History (Additional functionality)
  Future<void> addSosEvent(Map<String, dynamic> event) async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString(_sosHistoryKey);
    List<dynamic> history = [];
    
    if (historyJson != null) {
      history = jsonDecode(historyJson);
    }
    
    event['id'] = DateTime.now().millisecondsSinceEpoch.toString();
    event['timestamp'] = DateTime.now().toIso8601String();
    history.insert(0, event); // Add to beginning
    
    // Keep only last 50 events
    if (history.length > 50) {
      history = history.sublist(0, 50);
    }
    
    await prefs.setString(_sosHistoryKey, jsonEncode(history));
  }

  Future<List<Map<String, dynamic>>> getSosHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString(_sosHistoryKey);
    if (historyJson != null) {
      final history = jsonDecode(historyJson) as List;
      return history.map((event) => Map<String, dynamic>.from(event)).toList();
    }
    return [];
  }

  // Clear all data (for logout)
  Future<void> clearAllUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_contactsKey);
    await prefs.remove(_lastConnectedDeviceKey);
    await prefs.remove(_userSettingsKey);
    await prefs.remove(_sosHistoryKey);
    // Note: Don't use prefs.clear() as it might clear other app data
  }
}