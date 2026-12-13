import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:orbite/app_localizations.dart';

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? Colors.red : Theme.of(context).colorScheme.secondary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Colors.grey[800]!),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    this.onLocaleChanged,
    this.locale,
  });

  final Locale? locale;
  final ValueChanged<Locale>? onLocaleChanged;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(locale.settings),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // --- Section: Bahasa ---
          _SettingsSection(title: locale.language, children: [
            _LanguageOption(
              locale: widget.locale,
              isSelected: widget.locale != null && widget.locale == Locale('id', ''),
              onSelect: () => widget.onLocaleChanged?.call(Locale('id', '')),
              label: 'Indonesia',
            ),
            _LanguageOption(
              locale: const Locale('en', ''),
              isSelected: widget.locale != null && widget.locale == const Locale('en', ''),
              onSelect: () => widget.onLocaleChanged?.call(const Locale('en', '')),
              label: 'English',
            ),
          ]),
          const _SettingsDivider(),
          // --- Section: Akun ---
          _SettingsSection(title: 'Akun', children: [
            _SettingsTile(
              icon: Icons.person,
              title: locale.editProfile,
              onTap: () => _showEditProfileDialog(context),
            ),
            const _SettingsDivider(),
            _SettingsTile(
              icon: Icons.email,
              title: locale.changeEmail,
              onTap: () => _showChangeEmailDialog(context),
            ),
            const _SettingsDivider(),
            _SettingsTile(
              icon: Icons.lock,
              title: locale.changePassword,
              onTap: () => _showChangePasswordDialog(context),
            ),
          ]),
          const _SettingsDivider(),
          // --- Section: Lainnya ---
          _SettingsSection(title: 'Lainnya', children: [
            _SettingsTile(
              icon: Icons.logout,
              title: locale.logout,
              onTap: () => _handleLogout(context),
              isDestructive: true,
            ),
          ]),
        ],
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context) {
    final editLocale = AppLocalizations.of(context);
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(editLocale.editProfile),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(hintText: 'Nama lengkap'),
          style: const TextStyle(color: Colors.white),
          cursorColor: Colors.amber,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(editLocale.save),
          ),
        ],
      ),
    );
  }

  void _showChangeEmailDialog(BuildContext context) {
    final changeLocale = AppLocalizations.of(context);
    final emailController = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(changeLocale.changeEmail),
        content: TextField(
          controller: emailController,
          decoration: const InputDecoration(hintText: 'Alamat email baru'),
          style: const TextStyle(color: Colors.white),
          cursorColor: Colors.amber,
          keyboardType: TextInputType.emailAddress,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(changeLocale.save),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final changeLocale = AppLocalizations.of(context);
    final passwordController = TextEditingController();
    final confirmController = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(changeLocale.changePassword),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(hintText: 'Password lama'),
              style: const TextStyle(color: Colors.white),
              cursorColor: Colors.amber,
              obscureText: true,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: confirmController,
              decoration: const InputDecoration(hintText: 'Password baru'),
              style: const TextStyle(color: Colors.white),
              cursorColor: Colors.amber,
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(changeLocale.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(changeLocale.save),
          ),
        ],
      ),
    );
  }

  void _handleLogout(BuildContext context) async {
    if (!mounted) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 8),
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ...children,
      ],
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  const _SettingsDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 16, thickness: 1);
  }
}

class _LanguageOption extends StatefulWidget {
  const _LanguageOption({
    required this.locale,
    required this.isSelected,
    required this.onSelect,
    required this.label,
  });

  final Locale? locale;
  final bool isSelected;
  final VoidCallback onSelect;
  final String label;

  @override
  State<_LanguageOption> createState() => _LanguageOptionState();
}

class _LanguageOptionState extends State<_LanguageOption> {
  @override
  Widget build(BuildContext context) {
    final effectiveLocale = widget.locale ?? Locale('id', '');
    return RadioListTile<Locale>(
      title: Text(widget.label),
      value: effectiveLocale,
      groupValue: widget.isSelected ? effectiveLocale : null,
      onChanged: (_) => widget.onSelect?.call(),
      activeColor: Theme.of(context).colorScheme.secondary,
    );
  }
}