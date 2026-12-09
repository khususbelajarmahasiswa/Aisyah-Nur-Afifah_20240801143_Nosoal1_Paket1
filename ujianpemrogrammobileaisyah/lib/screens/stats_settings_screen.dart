import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class StatsSettingsScreen extends StatelessWidget {
  const StatsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ringkasan & Pengaturan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Statistics Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.pie_chart, color: Colors.teal),
                        SizedBox(width: 8),
                        Text(
                          'Statistik Koleksi Buku',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _statItem(
                          'Total Buku',
                          '${provider.totalBooks}',
                          Colors.blue,
                        ),
                        _statItem(
                          'Sudah Dibaca',
                          '${provider.readBooksCount}',
                          Colors.green,
                        ),
                        _statItem(
                          'Belum Dibaca',
                          '${provider.unreadBooksCount}',
                          Colors.red,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Settings Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const ListTile(
                    leading: Icon(Icons.settings, color: Colors.teal),
                    title: Text(
                      'Pengaturan Aplikasi',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.dark_mode),
                    title: const Text('Mode Gelap / Dark Mode'),
                    value: provider.isDarkMode,
                    onChanged: (val) => provider.toggleTheme(),
                  ),
                  ListTile(
                    leading: const Icon(Icons.language),
                    title: const Text('Bahasa (i18n / l10n)'),
                    subtitle: Text(
                      provider.locale.languageCode == 'id'
                          ? 'Indonesia (ID)'
                          : 'English (EN)',
                    ),
                    trailing: TextButton(
                      onPressed: () => provider.toggleLanguage(),
                      child: Text(
                        provider.locale.languageCode == 'id'
                            ? 'Ganti ke EN'
                            : 'Switch to ID',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Student Profile Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.person_pin, color: Colors.teal),
                        SizedBox(width: 8),
                        Text(
                          'Profil Mahasiswa',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _profileRow('Nama Lengkap', provider.studentName),
                    const SizedBox(height: 8),
                    _profileRow('NIM Mahasiswa', '${provider.studentNim} (Ganjil)'),
                    const SizedBox(height: 8),
                    _profileRow('Mata Kuliah', provider.studentClass),
                    const SizedBox(height: 8),
                    _profileRow('Ketentuan Layout', 'ListView (NIM Ganjil)'),
                    const SizedBox(height: 8),
                    _profileRow('Tema Warna', 'Teal / Hijau (NIM Ganjil)'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String title, String count, Color color) {
    return Column(
      children: [
        Text(
          count,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _profileRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
