import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../injection_container.dart';
import '../widgets/glass_card.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _tokenController = TextEditingController();
  final SharedPreferences _prefs = sl<SharedPreferences>();
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _tokenController.text = _prefs.getString('api_token') ?? '9e8825134a9d49d2ba4ab8e4adc09ee3';
    _notificationsEnabled = _prefs.getBool('notifications_enabled') ?? true;
  }

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _saveToken() async {
    await _prefs.setString('api_token', _tokenController.text.trim());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('API Token saved successfully!'),
          backgroundColor: AppColors.secondary,
        ),
      );
    }
  }

  Future<void> _clearCache() async {
    // Clear everything except the api_token and settings
    final token = _prefs.getString('api_token');
    final notifs = _prefs.getBool('notifications_enabled');
    
    await _prefs.clear();
    
    if (token != null) await _prefs.setString('api_token', token);
    if (notifs != null) await _prefs.setBool('notifications_enabled', notifs);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cache cleared successfully!'),
          backgroundColor: AppColors.secondary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SETTINGS'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'API Configuration',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(height: 12),
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'football-data.org API Token',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _tokenController,
                  decoration: InputDecoration(
                    hintText: 'Enter your API token...',
                    hintStyle: const TextStyle(color: AppColors.onSurfaceVariant),
                    filled: true,
                    fillColor: AppColors.background.withValues(alpha: 0.5),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.save, color: AppColors.secondary),
                      onPressed: _saveToken,
                    ),
                  ),
                  style: const TextStyle(color: Colors.white),
                  obscureText: true,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Get your free token from football-data.org',
                  style: TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'App Preferences',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(height: 12),
          GlassCard(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Match Notifications'),
                  subtitle: const Text('Get notified 1 hour before favorites play'),
                  activeTrackColor: AppColors.secondary,
                  value: _notificationsEnabled,
                  onChanged: (val) {
                    setState(() => _notificationsEnabled = val);
                    _prefs.setBool('notifications_enabled', val);
                  },
                ),
                const Divider(color: AppColors.dividerColor),
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  title: const Text('Clear Local Cache'),
                  subtitle: const Text('Free up space and refresh data'),
                  onTap: _clearCache,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Column(
              children: [
                const Icon(Icons.sports_soccer, size: 48, color: AppColors.onSurfaceVariant),
                const SizedBox(height: 8),
                const Text(
                  'Pitch Sense v1.0.0',
                  style: TextStyle(color: AppColors.onSurfaceVariant, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Built with Flutter',
                  style: TextStyle(color: AppColors.onSurfaceVariant.withValues(alpha: 0.5), fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
