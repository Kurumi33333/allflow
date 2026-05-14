import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _dailySummary = true;
  bool _saveSourceText = true;

  void _showMockDialog(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Settings', style: TextStyle(color: theme.colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 24)),
        centerTitle: false,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(icon: Icon(Icons.close, color: theme.colorScheme.onSurface), onPressed: () => Navigator.of(context).pop()),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          const SizedBox(height: 12),
          _buildProfileCard(theme),
          const SizedBox(height: 32),
          _buildSectionHeader(theme, 'Preferences'),
          _buildSettingTile(theme, icon: Icons.palette_outlined, title: 'App Theme', subtitle: 'Follow system', trailing: TextButton(onPressed: () => _showMockDialog('App Theme', 'Mock setting: theme changes are not persisted yet.'), child: Text('Change', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)))),
          _buildSettingTile(theme, icon: Icons.notifications_none_outlined, title: 'Default Reminders', subtitle: '1 day before, 2 hours before', hasChevron: true, onTap: () => _showMockDialog('Default Reminders', 'Mock setting: reminder presets can be configured here later.')),
          _buildSettingTile(theme, icon: Icons.access_time_outlined, title: 'Daily Summary', subtitle: '8:00 AM', trailing: Switch(value: _dailySummary, onChanged: (v) => setState(() => _dailySummary = v), activeThumbColor: theme.colorScheme.primary)),
          const SizedBox(height: 32),
          _buildSectionHeader(theme, 'AI & Privacy'),
          _buildSettingTile(theme, icon: Icons.history_outlined, title: 'Save Source Text', subtitle: 'Keep original text from captures', trailing: Switch(value: _saveSourceText, onChanged: (v) => setState(() => _saveSourceText = v), activeThumbColor: theme.colorScheme.primary)),
          _buildSettingTile(theme, icon: Icons.psychology_outlined, title: 'AI Parsing Privacy', subtitle: 'Data sent to DeepSeek for analysis', trailing: Icon(Icons.info_outline, color: theme.colorScheme.primary, size: 20), onTap: () => _showMockDialog('AI Parsing Privacy', 'Mock setting: privacy details are shown here without persistence.')),
          const SizedBox(height: 32),
          _buildSectionHeader(theme, 'Spaces'),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildProfileCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: theme.colorScheme.primaryContainer.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(24)),
      child: Row(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: theme.colorScheme.primary,
            child: Text('AR', style: TextStyle(color: theme.colorScheme.onPrimary, fontSize: 24, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Alex Rivera', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
                const SizedBox(height: 4),
                Text('alex.rivera@university.edu', style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 13)),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _showMockDialog('Edit Profile', 'Mock setting: profile editing is not persisted yet.'),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: theme.colorScheme.surface, shape: BoxShape.circle),
              child: Icon(Icons.edit, size: 18, color: theme.colorScheme.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(title, style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5)),
    );
  }

  Widget _buildSettingTile(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    bool hasChevron = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: theme.colorScheme.outlineVariant))),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.onSurfaceVariant, size: 24),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: theme.colorScheme.onSurface)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 13)),
                ],
              ),
            ),
            if (trailing != null) trailing,
            if (hasChevron) Icon(Icons.chevron_right, color: theme.colorScheme.onSurface, size: 20),
          ],
        ),
      ),
    );
  }
}
