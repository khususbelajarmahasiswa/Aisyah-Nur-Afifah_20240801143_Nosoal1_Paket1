import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/app_localizations.dart';
import 'models/user_model.dart';
import 'models/admin.dart';
import 'services/user_service.dart';
import 'services/admin_service.dart';

void main() {
  runApp(const MyApp());
}

// ==========================================
// MAIN APP
// ==========================================

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale locale = const Locale('id');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Praktikum Sesi 8 - User & Admin Manager',
      locale: locale,
      supportedLocales: const [
        Locale('id'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          primary: Colors.blue,
          secondary: Colors.deepOrange,
        ),
        useMaterial3: true,
      ),
      home: MainScreen(
        onLanguageChanged: (value) {
          setState(() {
            locale = Locale(value);
          });
        },
      ),
    );
  }
}

// ==========================================
// MAIN SCREEN WITH TAB NAVIGATION
// ==========================================

class MainScreen extends StatefulWidget {
  final Function(String) onLanguageChanged;

  const MainScreen({
    super.key,
    required this.onLanguageChanged,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'User & Admin Management',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Lokasi File JSON',
            onPressed: () async {
              final userPath = await UserService.getJsonFilePath();
              final adminPath = await AdminService.getJsonFilePath();
              if (context.mounted) {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Penyimpanan Data Local JSON'),
                    content: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'User JSON Path:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          SelectableText(
                            userPath,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: Colors.blueGrey,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Admin JSON Path:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          SelectableText(
                            adminPath,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: Colors.blueGrey,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Rumus ID berdasarkan NIM (N):\n'
                            '• User ID = 1000 + N\n'
                            '• Admin ID = 2000 + N',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Tutup'),
                      ),
                    ],
                  ),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.restore),
            tooltip: 'Reset Data JSON ke Default',
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Reset Data JSON?'),
                  content: const Text(
                    'Apakah Anda yakin ingin mengembalikan seluruh data User dan Admin ke data awal?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Batal'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              );

              if (confirmed == true) {
                await UserService.resetToDefault();
                await AdminService.resetToDefault();
                setState(() {});
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Data User dan Admin berhasil di-reset'),
                    ),
                  );
                }
              }
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            onSelected: widget.onLanguageChanged,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'id',
                child: Text('Bahasa Indonesia'),
              ),
              const PopupMenuItem(
                value: 'en',
                child: Text('English'),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.amber,
          tabs: const [
            Tab(icon: Icon(Icons.person), text: 'Daftar User'),
            Tab(icon: Icon(Icons.admin_panel_settings), text: 'Daftar Admin'),
            Tab(icon: Icon(Icons.api), text: 'API Tester'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          UserTab(),
          AdminTab(),
          ApiTesterTab(),
        ],
      ),
    );
  }
}

// ==========================================
// TAB 1 - USER LIST & OPERATIONS
// ==========================================

class UserTab extends StatefulWidget {
  const UserTab({super.key});

  @override
  State<UserTab> createState() => _UserTabState();
}

class _UserTabState extends State<UserTab> {
  late Future<List<User>> futureUsers;

  @override
  void initState() {
    super.initState();
    refreshData();
  }

  void refreshData() {
    setState(() {
      futureUsers = UserService.getUsers();
    });
  }

  void showUserDetail(int id) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final user = await UserService.getUser(id);
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.blue.shade100,
                  child: Text(user.name.isNotEmpty ? user.name[0] : 'U'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Detail User #${user.id}',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailTile('ID User', user.id.toString()),
                _detailTile('Nama', user.name),
                _detailTile('Email', user.email),
                _detailTile('Kota', user.city.isEmpty ? '-' : user.city),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Tutup'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void showAddUserDialog() {
    final nameController = TextEditingController(text: 'Pengguna Baru');
    final emailController = TextEditingController(text: 'user.nim345@praktikum.ac.id');
    final nimController = TextEditingController(text: '345');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('POST: Tambah User Baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nimController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '3 Digit Terakhir NIM (N)',
                  hintText: 'Contoh: 345',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama User',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email User',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 8),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: nimController,
                builder: (context, value, child) {
                  final n = int.tryParse(value.text) ?? 345;
                  return Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Rumus ID: 1000 + N ($n) = ${1000 + n}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final n = int.tryParse(nimController.text) ?? 345;
              final name = nameController.text.trim();
              final email = emailController.text.trim();

              if (name.isEmpty || email.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Nama dan Email tidak boleh kosong')),
                );
                return;
              }

              Navigator.pop(ctx);
              final newUser = await UserService.createUser(name, email, n: n);
              refreshData();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('User berhasil ditambahkan with ID ${newUser.id} (1000+$n)'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text('Simpan (POST)'),
          ),
        ],
      ),
    );
  }

  void showEditUserDialog(User user) {
    final nameController = TextEditingController(text: user.name);
    final emailController = TextEditingController(text: user.email);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('PUT: Edit User #${user.id}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nama',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              final email = emailController.text.trim();
              Navigator.pop(ctx);
              await UserService.updateUser(user.id, name, email);
              refreshData();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('User #${user.id} diperbarui (PUT)')),
                );
              }
            },
            child: const Text('Simpan (PUT)'),
          ),
        ],
      ),
    );
  }

  void handlePatchUser(User user) async {
    final updated = await UserService.patchUser(user.id);
    refreshData();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('PATCH: "${updated.name}"'),
          backgroundColor: Colors.purple,
        ),
      );
    }
  }

  void handleDeleteUser(User user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('DELETE User #${user.id}?'),
        content: Text('Apakah Anda yakin ingin menghapus User "${user.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await UserService.deleteUser(user.id);
      refreshData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success ? 'User #${user.id} berhasil dihapus (DELETE)' : 'Gagal menghapus User',
            ),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }

  static Widget _detailTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: showAddUserDialog,
        icon: const Icon(Icons.person_add),
        label: const Text('Tambah User (POST)'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<User>>(
        future: futureUsers,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 8),
                  Text('Error: ${snapshot.error}'),
                  ElevatedButton(onPressed: refreshData, child: const Text('Coba Lagi')),
                ],
              ),
            );
          }

          final users = snapshot.data ?? [];

          if (users.isEmpty) {
            return const Center(child: Text('Tidak ada data User'));
          }

          return RefreshIndicator(
            onRefresh: () async => refreshData(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                final isNimUser = user.id >= 1000;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: isNimUser ? 3 : 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: isNimUser
                        ? const BorderSide(color: Colors.blue, width: 1.5)
                        : BorderSide.none,
                  ),
                  child: ExpansionTile(
                    leading: CircleAvatar(
                      backgroundColor: isNimUser ? Colors.blue : Colors.blue.shade100,
                      foregroundColor: isNimUser ? Colors.white : Colors.blue,
                      child: Text(
                        user.name.isNotEmpty ? user.name[0] : 'U',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            user.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (isNimUser)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'ID: ${user.id} (1000+N)',
                              style: const TextStyle(fontSize: 10, color: Colors.blue, fontWeight: FontWeight.bold),
                            ),
                          ),
                      ],
                    ),
                    subtitle: Text('${user.email} • ${user.city}'),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.end,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => showUserDetail(user.id),
                              icon: const Icon(Icons.info, size: 16),
                              label: const Text('GET Detail'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => showEditUserDialog(user),
                              icon: const Icon(Icons.edit, size: 16),
                              label: const Text('PUT (Edit)'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => handlePatchUser(user),
                              icon: const Icon(Icons.extension, size: 16),
                              label: const Text('PATCH (+Flutter)'),
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.purple),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => handleDeleteUser(user),
                              icon: const Icon(Icons.delete, size: 16),
                              label: const Text('DELETE'),
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ==========================================
// TAB 2 - ADMIN LIST & OPERATIONS
// ==========================================

class AdminTab extends StatefulWidget {
  const AdminTab({super.key});

  @override
  State<AdminTab> createState() => _AdminTabState();
}

class _AdminTabState extends State<AdminTab> {
  late Future<List<Admin>> futureAdmins;

  @override
  void initState() {
    super.initState();
    refreshData();
  }

  void refreshData() {
    setState(() {
      futureAdmins = AdminService.getAdmins();
    });
  }

  // GET ADMIN DETAIL BY ID
  void showAdminDetail(int id) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final admin = await AdminService.getAdmin(id);
      if (mounted) {
        Navigator.pop(context); // Close progress dialog
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  child: Icon(Icons.admin_panel_settings),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Detail Admin #${admin.id}',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailTile('ID Admin', admin.id.toString()),
                _detailTile('Nama', admin.name),
                _detailTile('Email', admin.email),
                _detailTile('Departemen', admin.department),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Tutup'),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.delete, size: 16),
                label: const Text('Hapus Admin (DELETE)'),
                onPressed: () {
                  Navigator.pop(ctx);
                  handleDeleteAdmin(admin);
                },
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  // DELETE ADMIN BY ID
  void handleDeleteAdmin(Admin admin) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Admin #${admin.id}?'),
        content: Text(
          'Apakah Anda yakin ingin menghapus Admin "${admin.name}" (ID: ${admin.id})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus Admin'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await AdminService.deleteAdmin(admin.id);
      refreshData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Admin #${admin.id} (${admin.name}) berhasil dihapus!'
                  : 'Gagal menghapus Admin #${admin.id}',
            ),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }

  // CREATE ADMIN (ID: 2000 + N)
  void showAddAdminDialog() {
    final nameController = TextEditingController(text: 'Admin Baru');
    final emailController = TextEditingController(text: 'admin.nim345@praktikum.ac.id');
    final deptController = TextEditingController(text: 'IT Operations');
    final nimController = TextEditingController(text: '345');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Admin Baru (POST)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nimController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '3 Digit Terakhir NIM (N)',
                  hintText: 'Contoh: 345',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Admin',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Admin',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: deptController,
                decoration: const InputDecoration(
                  labelText: 'Departemen',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.business),
                ),
              ),
              const SizedBox(height: 8),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: nimController,
                builder: (context, value, child) {
                  final n = int.tryParse(value.text) ?? 345;
                  return Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.deepOrange.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Rumus ID Admin: 2000 + N ($n) = ${2000 + n}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrange,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final n = int.tryParse(nimController.text) ?? 345;
              final name = nameController.text.trim();
              final email = emailController.text.trim();
              final dept = deptController.text.trim();

              if (name.isEmpty || email.isEmpty || dept.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Semua field wajib diisi')),
                );
                return;
              }

              Navigator.pop(ctx);
              final newAdmin = await AdminService.createAdmin(
                name: name,
                email: email,
                department: dept,
                n: n,
              );
              refreshData();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Admin #${newAdmin.id} berhasil ditambahkan!'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text('Simpan Admin'),
          ),
        ],
      ),
    );
  }

  static Widget _detailTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: showAddAdminDialog,
        icon: const Icon(Icons.add_moderator),
        label: const Text('Tambah Admin (2000+N)'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Admin>>(
        future: futureAdmins,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 8),
                  Text('Error: ${snapshot.error}'),
                  ElevatedButton(onPressed: refreshData, child: const Text('Coba Lagi')),
                ],
              ),
            );
          }

          final admins = snapshot.data ?? [];

          if (admins.isEmpty) {
            return const Center(child: Text('Tidak ada data Admin'));
          }

          return RefreshIndicator(
            onRefresh: () async => refreshData(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: admins.length,
              itemBuilder: (context, index) {
                final admin = admins[index];
                final isNimAdmin = admin.id >= 2000;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: isNimAdmin ? 3 : 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: isNimAdmin
                        ? const BorderSide(color: Colors.deepOrange, width: 1.5)
                        : BorderSide.none,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isNimAdmin ? Colors.deepOrange : Colors.orange.shade100,
                      foregroundColor: isNimAdmin ? Colors.white : Colors.deepOrange,
                      child: const Icon(Icons.security),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            admin.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (isNimAdmin)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.deepOrange.shade100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'ID: ${admin.id} (2000+N)',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.deepOrange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(admin.email),
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Dept: ${admin.department}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.info_outline, color: Colors.blue),
                          tooltip: 'Detail Admin (GET)',
                          onPressed: () => showAdminDetail(admin.id),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          tooltip: 'Hapus Admin (DELETE)',
                          onPressed: () => handleDeleteAdmin(admin),
                        ),
                      ],
                    ),
                    onTap: () => showAdminDetail(admin.id),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ==========================================
// TAB 3 - INTERACTIVE API METHOD TESTER
// ==========================================

class ApiTesterTab extends StatefulWidget {
  const ApiTesterTab({super.key});

  @override
  State<ApiTesterTab> createState() => _ApiTesterTabState();
}

class _ApiTesterTabState extends State<ApiTesterTab> {
  String selectedTarget = 'USER'; // 'USER' or 'ADMIN'
  String selectedMethod = 'GET';

  final nimController = TextEditingController(text: '345');
  final idController = TextEditingController(text: '1345');
  final nameController = TextEditingController(text: 'Tester NIM 345');
  final emailController = TextEditingController(text: 'tester345@praktikum.ac.id');
  final deptController = TextEditingController(text: 'Software Engineering');

  bool isLoading = false;
  dynamic result;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _updateIdByNim();
  }

  void _updateIdByNim() {
    final n = int.tryParse(nimController.text) ?? 345;
    if (selectedTarget == 'USER') {
      idController.text = (1000 + n).toString();
    } else {
      idController.text = (2000 + n).toString();
    }
  }

  @override
  void dispose() {
    nimController.dispose();
    idController.dispose();
    nameController.dispose();
    emailController.dispose();
    deptController.dispose();
    super.dispose();
  }

  Future<void> sendRequest() async {
    final n = int.tryParse(nimController.text) ?? 345;
    final id = int.tryParse(idController.text);

    if (selectedMethod != 'POST' && id == null && selectedMethod != 'GET_ALL') {
      showMessage('Masukkan ID yang valid');
      return;
    }

    setState(() {
      isLoading = true;
      result = null;
      errorMessage = null;
    });

    try {
      dynamic response;

      if (selectedTarget == 'USER') {
        switch (selectedMethod) {
          case 'GET':
            if (id == null) {
              response = await UserService.getUsersRaw();
            } else {
              response = await UserService.getUserRaw(id);
            }
            break;
          case 'POST':
            final u = await UserService.createUser(
              nameController.text.trim(),
              emailController.text.trim(),
              n: n,
            );
            response = u.toJson();
            break;
          case 'PUT':
            final u = await UserService.updateUser(
              id!,
              nameController.text.trim(),
              emailController.text.trim(),
            );
            response = u.toJson();
            break;
          case 'PATCH':
            final u = await UserService.patchUser(
              id!,
              nameController.text.trim(),
            );
            response = u.toJson();
            break;
          case 'DELETE':
            final success = await UserService.deleteUser(id!);
            response = {
              'success': success,
              'id': id,
              'message': success
                  ? 'User ID $id berhasil dihapus'
                  : 'Gagal menghapus User ID $id',
            };
            break;
        }
      } else {
        // ADMIN TARGET
        switch (selectedMethod) {
          case 'GET':
            if (id == null) {
              response = await AdminService.getAdminsRaw();
            } else {
              response = await AdminService.getAdminRaw(id);
            }
            break;
          case 'POST':
            final a = await AdminService.createAdmin(
              name: nameController.text.trim(),
              email: emailController.text.trim(),
              department: deptController.text.trim(),
              n: n,
            );
            response = a.toJson();
            break;
          case 'DELETE':
            final success = await AdminService.deleteAdmin(id!);
            response = {
              'success': success,
              'id': id,
              'message': success
                  ? 'Admin ID $id berhasil dihapus'
                  : 'Gagal menghapus Admin ID $id',
            };
            break;
        }
      }

      setState(() {
        result = response;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final n = int.tryParse(nimController.text) ?? 345;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // NIM CONFIGURATION CARD
          Card(
            color: Colors.blue.shade50,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Konfigurasi NIM & Variable N',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: nimController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: '3 Digit NIM (N)',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          onChanged: (val) {
                            setState(() {
                              _updateIdByNim();
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ID User (1000+N): ${1000 + n}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                            Text(
                              'ID Admin (2000+N): ${2000 + n}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.deepOrange),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // MODEL TARGET SELECTION
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('User Model')),
                  selected: selectedTarget == 'USER',
                  selectedColor: Colors.blue.shade100,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        selectedTarget = 'USER';
                        selectedMethod = 'GET';
                        _updateIdByNim();
                        result = null;
                        errorMessage = null;
                      });
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Admin Model')),
                  selected: selectedTarget == 'ADMIN',
                  selectedColor: Colors.deepOrange.shade100,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        selectedTarget = 'ADMIN';
                        selectedMethod = 'GET';
                        _updateIdByNim();
                        result = null;
                        errorMessage = null;
                      });
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // METHOD SELECTOR
          const Text('HTTP Method', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: selectedMethod,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.api),
            ),
            items: selectedTarget == 'USER'
                ? const [
                    DropdownMenuItem(value: 'GET', child: Text('GET - Mengambil Data User (by ID/All)')),
                    DropdownMenuItem(value: 'POST', child: Text('POST - Tambah User (1000 + N)')),
                    DropdownMenuItem(value: 'PUT', child: Text('PUT - Perbarui Nama & Email User')),
                    DropdownMenuItem(value: 'PATCH', child: Text('PATCH - Tambah "- Flutter Developer"')),
                    DropdownMenuItem(value: 'DELETE', child: Text('DELETE - Hapus User by ID')),
                  ]
                : const [
                    DropdownMenuItem(value: 'GET', child: Text('GET - Mengambil Data Admin (by ID/All)')),
                    DropdownMenuItem(value: 'POST', child: Text('POST - Tambah Admin (2000 + N)')),
                    DropdownMenuItem(value: 'DELETE', child: Text('DELETE - Hapus Admin by ID')),
                  ],
            onChanged: (val) {
              setState(() {
                selectedMethod = val!;
                result = null;
                errorMessage = null;
              });
            },
          ),
          const SizedBox(height: 16),

          // ID INPUT
          TextField(
            controller: idController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: selectedTarget == 'USER' ? 'ID User' : 'ID Admin',
              hintText: selectedTarget == 'USER' ? 'Default: ${1000 + n}' : 'Default: ${2000 + n}',
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.numbers),
            ),
          ),
          const SizedBox(height: 12),

          // NAME & EMAIL INPUT (IF POST/PUT/PATCH)
          if (selectedMethod == 'POST' || selectedMethod == 'PUT' || selectedMethod == 'PATCH') ...[
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nama',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 12),
          ],

          if (selectedMethod == 'POST' || selectedMethod == 'PUT') ...[
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
            ),
            const SizedBox(height: 12),
          ],

          if (selectedTarget == 'ADMIN' && selectedMethod == 'POST') ...[
            TextField(
              controller: deptController,
              decoration: const InputDecoration(
                labelText: 'Departemen',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.business),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // SEND BUTTON
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : sendRequest,
              icon: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.send),
              label: Text(isLoading ? 'Sending Request...' : 'Send $selectedMethod Request'),
              style: ElevatedButton.styleFrom(
                backgroundColor: selectedTarget == 'USER' ? Colors.blue : Colors.deepOrange,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // RESPONSE DISPLAY
          if (result != null || errorMessage != null) ...[
            const Text(
              'Response Result',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: errorMessage != null
                    ? Colors.red.shade50
                    : Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: errorMessage != null ? Colors.red : Colors.green,
                ),
              ),
              child: SelectableText(
                errorMessage != null
                    ? errorMessage!
                    : const JsonEncoder.withIndent('  ').convert(result),
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
