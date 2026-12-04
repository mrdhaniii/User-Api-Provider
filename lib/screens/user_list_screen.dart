import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../providers/user_provider.dart';
import '../widgets/user_card.dart';
import 'post_list_screen.dart';
import 'user_detail_screen.dart';

/// Halaman untuk menampilkan daftar user dari API.
class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Hanya fetch jika data belum ada di cache (Latihan 5)
      context.read<UserProvider>().fetchUsers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Latihan 3: Menggunakan context.select agar hanya rebuild bagian terkait
    final isLoading = context.select((UserProvider p) => p.isLoading);
    final errorMessage = context.select((UserProvider p) => p.errorMessage);
    final users = context.select((UserProvider p) => p.users);
    final isDataLoaded = context.select((UserProvider p) => p.isDataLoaded);

    // Latihan 2: Filter user berdasarkan nama atau email secara real-time
    final filteredUsers = users.where((user) {
      if (_searchQuery.isEmpty) return true;
      final query = _searchQuery.toLowerCase();
      return user.name.toLowerCase().contains(query) ||
          user.email.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Pengguna'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          // Tombol menuju halaman Posts (Latihan 1)
          IconButton(
            icon: const Icon(Icons.article_outlined),
            tooltip: 'Lihat Posts',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PostListScreen()),
              );
            },
          ),
          // Tombol Force Refresh (Latihan 5)
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Force Refresh',
            onPressed: () {
              context.read<UserProvider>().forceRefresh();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Latihan 2: Input Pencarian
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari berdasarkan nama atau email...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          // Latihan 5: Status Cache & Tombol Force Refresh
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isDataLoaded
                      ? 'Cache aktif (${filteredUsers.length} pengguna)'
                      : 'Belum ada data cache',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                TextButton.icon(
                  onPressed: isLoading
                      ? null
                      : () => context.read<UserProvider>().forceRefresh(),
                  icon: const Icon(Icons.sync, size: 16),
                  label: const Text('Force Refresh'),
                ),
              ],
            ),
          ),

          // Konten Utama
          Expanded(
            child: _buildBody(
              isLoading: isLoading,
              errorMessage: errorMessage,
              users: users,
              filteredUsers: filteredUsers,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody({
    required bool isLoading,
    required String? errorMessage,
    required List<User> users,
    required List<User> filteredUsers,
  }) {
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Memuat data...'),
          ],
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              const Text(
                'Terjadi Kesalahan',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  context.read<UserProvider>().forceRefresh();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (users.isEmpty) {
      return const Center(child: Text('Tidak ada data pengguna'));
    }

    if (filteredUsers.isEmpty) {
      return Center(
        child: Text('Tidak ditemukan hasil untuk "$_searchQuery"'),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<UserProvider>().forceRefresh(),
      child: ListView.builder(
        itemCount: filteredUsers.length,
        itemBuilder: (context, index) {
          final user = filteredUsers[index];
          return UserCard(
            user: user,
            // Latihan 4: Navigasi ke UserDetailScreen via MaterialPageRoute
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UserDetailScreen(user: user),
                ),
              );
            },
          );
        },
      ),
    );
  }
}