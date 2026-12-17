
import 'package:flutter/material.dart';

import '../services/theme_service.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),

      body: ValueListenableBuilder<ThemeMode>(
        valueListenable: appThemeMode,

        builder: (context, mode, child) {
          final isDark = mode == ThemeMode.dark;

          return ListView(
            padding: const EdgeInsets.all(16),

            children: [
              Card(
                child: SwitchListTile(
                  secondary: Icon(
                    isDark
                        ? Icons.dark_mode
                        : Icons.light_mode,
                  ),

                  title: const Text('Tema Gelap'),

                  subtitle: Text(
                    isDark
                        ? 'Tema gelap aktif'
                        : 'Tema terang aktif',
                  ),

                  value: isDark,

                  onChanged: (value) {
                    saveTheme(value);
                  },
                ),
              ),

              const SizedBox(height: 15),

              const Text(
                'Pengaturan tema akan disimpan pada perangkat '
                'dan tetap digunakan ketika aplikasi dibuka kembali.',
              ),
            ],
          );
        },
      ),
    );
  }
}
