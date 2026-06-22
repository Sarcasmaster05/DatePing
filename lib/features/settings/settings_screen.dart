import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/constants/app_colors.dart';
import '../../providers/settings_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    setState(() => _appVersion = '${info.version} (${info.buildNumber})');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Notification section
          _sectionHeader('Notifications', isDark),
          const SizedBox(height: 8),
          _settingsCard(
            isDark,
            children: [
              _switchTile(
                isDark: isDark,
                icon: Icons.notifications_active_rounded,
                title: '30 Days Before Expiry',
                subtitle: 'Get notified 30 days before a product expires',
                value: settings.notify30d,
                onChanged: settings.setNotify30d,
                color: AppColors.primary,
              ),
              _divider(),
              _switchTile(
                isDark: isDark,
                icon: Icons.warning_amber_rounded,
                title: '7 Days Before Expiry',
                subtitle: 'Get notified 7 days before expiry',
                value: settings.notify7d,
                onChanged: settings.setNotify7d,
                color: AppColors.warning,
              ),
              _divider(),
              _switchTile(
                isDark: isDark,
                icon: Icons.error_outline_rounded,
                title: 'On Expiry Day',
                subtitle: 'Get notified on the day of expiry',
                value: settings.notify0d,
                onChanged: settings.setNotify0d,
                color: AppColors.expired,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Privacy section
          _sectionHeader('Privacy & Data', isDark),
          const SizedBox(height: 8),
          _settingsCard(
            isDark,
            children: [
              _infoTile(
                isDark: isDark,
                icon: Icons.lock_rounded,
                title: 'Offline First',
                subtitle: 'All data stored locally on your device',
                color: AppColors.safe,
              ),
              _divider(),
              _infoTile(
                isDark: isDark,
                icon: Icons.cloud_off_rounded,
                title: 'No Cloud Sync',
                subtitle: 'No internet connection required',
                color: AppColors.accent,
              ),
              _divider(),
              _infoTile(
                isDark: isDark,
                icon: Icons.person_off_rounded,
                title: 'No Account Required',
                subtitle: 'No sign up, no login, full privacy',
                color: AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // About section
          _sectionHeader('About', isDark),
          const SizedBox(height: 8),
          _settingsCard(
            isDark,
            children: [
              _infoTile(
                isDark: isDark,
                icon: Icons.calendar_month_rounded,
                title: 'DatePing',
                subtitle: 'Never miss an expiry date',
                color: AppColors.primary,
              ),
              _divider(),
              _infoTile(
                isDark: isDark,
                icon: Icons.info_outline_rounded,
                title: 'Version',
                subtitle: _appVersion.isEmpty ? 'Loading...' : _appVersion,
                color: AppColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 40),

          // Footer
          Center(
            child: Column(
              children: [
                const Icon(Icons.favorite_rounded,
                    color: AppColors.expired, size: 20),
                const SizedBox(height: 4),
                Text(
                  'Made with care for your health & safety',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white38 : AppColors.textLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, bool isDark) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppColors.textMuted,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _settingsCard(bool isDark, {required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    ).animate().fadeIn().slideY(begin: 0.05);
  }

  Widget _switchTile({
    required bool isDark,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Future<void> Function(bool) onChanged,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : AppColors.textDark)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textMuted)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _infoTile({
    required bool isDark,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : AppColors.textDark)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() =>
      const Divider(height: 0, indent: 58, endIndent: 0);
}
