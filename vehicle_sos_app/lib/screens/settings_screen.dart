import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:vehicle_sos_app/screens/auth/login_screen.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Existing settings
  bool autoEmergencyCall = true;
  bool gpsTracking = true;
  bool fireDetection = true;
  bool crashDetection = true;
  bool voiceAlerts = false;
  
  // New settings
  bool autoConnect = true;
  bool soundEnabled = true;
  bool vibrationEnabled = true;
  bool batteryOptimization = true;
  bool darkMode = false;
  int emergencyTimeout = 10; // seconds
  
  User? _currentUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadSettings();
  }

  Future<void> _loadUserData() async {
    try {
      final user = await LocalAuthService.instance.getCurrentUser();
      setState(() {
        _currentUser = user;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadSettings() async {
    try {
      final settings = await StorageService.instance.getUserSettings();
      setState(() {
        autoConnect = settings['autoConnect'] ?? true;
        soundEnabled = settings['soundEnabled'] ?? true;
        vibrationEnabled = settings['vibrationEnabled'] ?? true;
        batteryOptimization = settings['batteryOptimization'] ?? true;
        darkMode = settings['darkMode'] ?? false;
        emergencyTimeout = settings['emergencyTimeout'] ?? 10;
        
        // Load existing settings from storage if available
        autoEmergencyCall = settings['autoEmergencyCall'] ?? true;
        gpsTracking = settings['gpsTracking'] ?? true;
        fireDetection = settings['fireDetection'] ?? true;
        crashDetection = settings['crashDetection'] ?? true;
        voiceAlerts = settings['voiceAlerts'] ?? false;
      });
    } catch (e) {
      print('Error loading settings: $e');
    }
  }

  Future<void> _saveSettings() async {
    try {
      final settings = {
        'autoConnect': autoConnect,
        'soundEnabled': soundEnabled,
        'vibrationEnabled': vibrationEnabled,
        'batteryOptimization': batteryOptimization,
        'darkMode': darkMode,
        'emergencyTimeout': emergencyTimeout,
        'autoEmergencyCall': autoEmergencyCall,
        'gpsTracking': gpsTracking,
        'fireDetection': fireDetection,
        'crashDetection': crashDetection,
        'voiceAlerts': voiceAlerts,
      };
      await StorageService.instance.saveUserSettings(settings);
    } catch (e) {
      print('Error saving settings: $e');
    }
  }

  Future<void> _logout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(LucideIcons.log_out, color: Colors.red),
            SizedBox(width: 8),
            Text('Confirm Logout'),
          ],
        ),
        content: const Text('Are you sure you want to logout? This will clear all local data.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // Close dialog
              
              await LocalAuthService.instance.logout();
              await StorageService.instance.clearAllUserData();
              
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showTimeoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Emergency Timeout'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Current timeout: $emergencyTimeout seconds'),
            const SizedBox(height: 16),
            Slider(
              value: emergencyTimeout.toDouble(),
              min: 5,
              max: 30,
              divisions: 5,
              label: '$emergencyTimeout seconds',
              onChanged: (value) {
                setState(() {
                  emergencyTimeout = value.round();
                });
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              _saveSettings();
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Profile Section
            _buildProfileSection(),
            const SizedBox(height: 20),
            
            // Safety & Emergency Settings
            _buildSectionCard(
              'Safety & Emergency',
              LucideIcons.shield_alert,
              [
                _buildSettingsSwitch(
                  'Auto Emergency Call',
                  'Automatically call emergency contacts during incidents',
                  autoEmergencyCall,
                  (value) => setState(() => autoEmergencyCall = value),
                ),
                _buildSettingsSwitch(
                  'GPS Tracking',
                  'Enable real-time location tracking',
                  gpsTracking,
                  (value) => setState(() => gpsTracking = value),
                ),
                _buildSettingsSwitch(
                  'Fire Detection',
                  'Monitor for fire incidents in vehicle',
                  fireDetection,
                  (value) => setState(() => fireDetection = value),
                ),
                _buildSettingsSwitch(
                  'Crash Detection',
                  'Detect vehicle crashes automatically',
                  crashDetection,
                  (value) => setState(() => crashDetection = value),
                ),
                _buildSettingsTile(
                  'Emergency Timeout',
                  'Time before auto-calling emergency contacts',
                  '$emergencyTimeout seconds',
                  LucideIcons.timer,
                  _showTimeoutDialog,
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Bluetooth & Device Settings
            _buildSectionCard(
              'Device & Connectivity',
              LucideIcons.bluetooth,
              [
                _buildSettingsSwitch(
                  'Auto Connect to Device',
                  'Automatically connect to last paired device',
                  autoConnect,
                  (value) => setState(() => autoConnect = value),
                ),
                _buildSettingsSwitch(
                  'Battery Optimization',
                  'Optimize battery usage for longer operation',
                  batteryOptimization,
                  (value) => setState(() => batteryOptimization = value),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Notifications & Alerts
            _buildSectionCard(
              'Notifications & Alerts',
              LucideIcons.bell,
              [
                _buildSettingsSwitch(
                  'Voice Alerts',
                  'Enable voice notifications for incidents',
                  voiceAlerts,
                  (value) => setState(() => voiceAlerts = value),
                ),
                _buildSettingsSwitch(
                  'Sound Notifications',
                  'Play sound for SOS alerts',
                  soundEnabled,
                  (value) => setState(() => soundEnabled = value),
                ),
                _buildSettingsSwitch(
                  'Vibration',
                  'Vibrate for notifications',
                  vibrationEnabled,
                  (value) => setState(() => vibrationEnabled = value),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // App Settings
            _buildSectionCard(
              'App Settings',
              LucideIcons.smartphone,
              [
                _buildSettingsSwitch(
                  'Dark Mode',
                  'Use dark theme for the app',
                  darkMode,
                  (value) => setState(() => darkMode = value),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Account Actions
            _buildSectionCard(
              'Account',
              LucideIcons.user,
              [
                _buildActionTile(
                  'Logout',
                  'Sign out of your account',
                  LucideIcons.log_out,
                  Colors.red,
                  _logout,
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // App Info
            _buildAppInfoSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.blue,
              child: Text(
                _currentUser?.name.substring(0, 1).toUpperCase() ?? 'U',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _currentUser?.name ?? 'Unknown User',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _currentUser?.email ?? '',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _currentUser?.phone ?? '',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, IconData icon, List<Widget> children) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsSwitch(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: const TextStyle(fontSize: 16)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      trailing: Switch(
        value: value,
        onChanged: (newValue) {
          onChanged(newValue);
          _saveSettings();
        },
        activeColor: Colors.blue,
      ),
    );
  }

  Widget _buildSettingsTile(String title, String subtitle, String value, IconData icon, VoidCallback onTap) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Colors.blue),
      title: Text(title, style: const TextStyle(fontSize: 16)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: TextStyle(color: Colors.grey[600])),
          const Icon(LucideIcons.chevron_right, size: 16),
        ],
      ),
      onTap: onTap,
    );
  }

  Widget _buildActionTile(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(fontSize: 16, color: color)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      trailing: Icon(LucideIcons.chevron_right, size: 16, color: color),
      onTap: onTap,
    );
  }

  Widget _buildAppInfoSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(LucideIcons.car, size: 40, color: Colors.blue),
            const SizedBox(height: 8),
            const Text(
              'Vehicle SOS',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Version 1.0.0',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your safety companion for vehicle emergencies',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}