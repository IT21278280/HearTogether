import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/admin_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _emailNotifications = true;
  bool _pushNotifications = true;
  bool _maintenanceMode = false;
  bool _userRegistration = true;
  bool _autoModeration = true;
  String _selectedTheme = 'Light';
  String _selectedLanguage = 'English';
  
  final List<String> _themes = ['Light', 'Dark', 'Auto'];
  final List<String> _languages = ['English', 'Sinhala', 'Tamil'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('System Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to Dashboard',
          onPressed: () => context.go('/dashboard'),
        ),
        actions: [
          Tooltip(
            message: 'Save all settings',
            child: ElevatedButton.icon(
              onPressed: _saveSettings,
              icon: const Icon(Icons.save),
              label: const Text('Save'),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AdminTheme.backgroundGradient,
        ),
        child: Padding(
          padding: EdgeInsets.all(AdminTheme.getResponsivePadding(context)),
          child: SingleChildScrollView(
            child: Column(
              children: [
                _buildGeneralSettings(),
                const SizedBox(height: 24),
                _buildNotificationSettings(),
                const SizedBox(height: 24),
                _buildSystemSettings(),
                const SizedBox(height: 24),
                _buildSecuritySettings(),
                const SizedBox(height: 24),
                _buildMaintenanceSettings(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGeneralSettings() {
    return _buildSettingsCard(
      'General Settings',
      Icons.settings,
      [
        _buildDropdownSetting(
          'Theme',
          _selectedTheme,
          _themes,
          (value) => setState(() => _selectedTheme = value!),
          Icons.palette,
        ),
        _buildDropdownSetting(
          'Language',
          _selectedLanguage,
          _languages,
          (value) => setState(() => _selectedLanguage = value!),
          Icons.language,
        ),
      ],
    );
  }

  Widget _buildNotificationSettings() {
    return _buildSettingsCard(
      'Notification Settings',
      Icons.notifications,
      [
        _buildSwitchSetting(
          'Email Notifications',
          'Receive notifications via email',
          _emailNotifications,
          (value) => setState(() => _emailNotifications = value),
          Icons.email,
        ),
        _buildSwitchSetting(
          'Push Notifications',
          'Receive push notifications',
          _pushNotifications,
          (value) => setState(() => _pushNotifications = value),
          Icons.notifications_active,
        ),
      ],
    );
  }

  Widget _buildSystemSettings() {
    return _buildSettingsCard(
      'System Settings',
      Icons.computer,
      [
        _buildSwitchSetting(
          'User Registration',
          'Allow new users to register',
          _userRegistration,
          (value) => setState(() => _userRegistration = value),
          Icons.person_add,
        ),
        _buildSwitchSetting(
          'Auto Moderation',
          'Automatically moderate content',
          _autoModeration,
          (value) => setState(() => _autoModeration = value),
          Icons.auto_fix_high,
        ),
      ],
    );
  }

  Widget _buildSecuritySettings() {
    return _buildSettingsCard(
      'Security Settings',
      Icons.security,
      [
        _buildActionSetting(
          'Change Admin Password',
          'Update your admin password',
          Icons.lock,
          _changePassword,
        ),
        _buildActionSetting(
          'Two-Factor Authentication',
          'Enable 2FA for enhanced security',
          Icons.verified_user,
          _setup2FA,
        ),
        _buildActionSetting(
          'API Keys',
          'Manage API keys and tokens',
          Icons.key,
          _manageAPIKeys,
        ),
      ],
    );
  }

  Widget _buildMaintenanceSettings() {
    return _buildSettingsCard(
      'Maintenance',
      Icons.build,
      [
        _buildSwitchSetting(
          'Maintenance Mode',
          'Put the system in maintenance mode',
          _maintenanceMode,
          (value) => setState(() => _maintenanceMode = value),
          Icons.construction,
        ),
        _buildActionSetting(
          'Database Backup',
          'Create a backup of the database',
          Icons.backup,
          _createBackup,
        ),
        _buildActionSetting(
          'Clear Cache',
          'Clear system cache and temporary files',
          Icons.clear_all,
          _clearCache,
        ),
        _buildActionSetting(
          'System Logs',
          'View and download system logs',
          Icons.description,
          _viewLogs,
        ),
      ],
    );
  }

  Widget _buildSettingsCard(String title, IconData icon, List<Widget> children) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        decoration: BoxDecoration(
          gradient: AdminTheme.cardGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AdminTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AdminTheme.lividBrown,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchSetting(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: AdminTheme.buccaneer, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AdminTheme.lividBrown,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: AdminTheme.buccaneer.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AdminTheme.goldenGrass,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownSetting(
    String title,
    String value,
    List<String> options,
    ValueChanged<String?> onChanged,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: AdminTheme.buccaneer, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AdminTheme.lividBrown,
              ),
            ),
          ),
          SizedBox(
            width: 150,
            child: DropdownButtonFormField<String>(
              initialValue: value,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: options.map((option) => 
                DropdownMenuItem(value: option, child: Text(option))
              ).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionSetting(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(icon, color: AdminTheme.buccaneer, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AdminTheme.lividBrown,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: AdminTheme.buccaneer.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: AdminTheme.buccaneer,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _saveSettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings saved successfully'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _changePassword() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Password'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Current Password',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            SizedBox(height: 16),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'New Password',
                prefixIcon: Icon(Icons.lock),
              ),
            ),
            SizedBox(height: 16),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Confirm New Password',
                prefixIcon: Icon(Icons.lock),
              ),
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
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Password changed successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Change Password'),
          ),
        ],
      ),
    );
  }

  void _setup2FA() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('2FA setup will be implemented'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _manageAPIKeys() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('API key management will be implemented'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _createBackup() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Backup'),
        content: const Text('Are you sure you want to create a database backup? This may take a few minutes.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Database backup started'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Create Backup'),
          ),
        ],
      ),
    );
  }

  void _clearCache() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text('Are you sure you want to clear the system cache? This will improve performance but may temporarily slow down the system.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Cache cleared successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Clear Cache'),
          ),
        ],
      ),
    );
  }

  void _viewLogs() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('System logs viewer will be implemented'),
        backgroundColor: Colors.blue,
      ),
    );
  }
}
