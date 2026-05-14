import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _dailySummary = true;
  bool _saveSourceText = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          const SizedBox(height: 12),
          _buildProfileCard(),
          const SizedBox(height: 32),
          _buildSectionHeader('Preferences'),
          _buildSettingTile(
            icon: Icons.palette_outlined,
            title: 'App Theme',
            subtitle: 'Follow system',
            trailing: TextButton(
              onPressed: () => debugPrint('Change theme'),
              child: const Text(
                'Change',
                style: TextStyle(
                  color: Color(0xFF5D5FEF),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          _buildSettingTile(
            icon: Icons.notifications_none_outlined,
            title: 'Default Reminders',
            subtitle: '1 day before, 2 hours before',
            hasChevron: true,
            onTap: () => debugPrint('Default Reminders'),
          ),
          _buildSettingTile(
            icon: Icons.access_time_outlined,
            title: 'Daily Summary',
            subtitle: '8:00 AM',
            trailing: Switch(
              value: _dailySummary,
              onChanged: (v) => setState(() => _dailySummary = v),
              activeThumbColor: const Color(0xFF5D5FEF),
            ),
          ),
          const SizedBox(height: 32),
          _buildSectionHeader('AI & Privacy'),
          _buildSettingTile(
            icon: Icons.history_outlined,
            title: 'Save Source Text',
            subtitle: 'Keep original text from captures',
            trailing: Switch(
              value: _saveSourceText,
              onChanged: (v) => setState(() => _saveSourceText = v),
              activeThumbColor: const Color(0xFF5D5FEF),
            ),
          ),
          _buildSettingTile(
            icon: Icons.psychology_outlined,
            title: 'AI Parsing Privacy',
            subtitle: 'Data sent to DeepSeek for analysis',
            trailing: const Icon(
              Icons.info_outline,
              color: Color(0xFF5D5FEF),
              size: 20,
            ),
            onTap: () => debugPrint('AI Parsing Privacy'),
          ),
          const SizedBox(height: 32),
          _buildSectionHeader('Spaces'),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF0EFFF),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 36,
            backgroundColor: Color(0xFF5D5FEF),
            child: Text(
              'AR',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 20),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alex Rivera',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'alex.rivera@university.edu',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => debugPrint('Edit profile'),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.edit, size: 18, color: Color(0xFF5D5FEF)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF5D5FEF),
          fontWeight: FontWeight.bold,
          fontSize: 13,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSettingTile({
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
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFF5F5F5))),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.grey[600], size: 24),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey[500], fontSize: 13),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing,
            if (hasChevron)
              const Icon(Icons.chevron_right, color: Colors.black, size: 20),
          ],
        ),
      ),
    );
  }
}
