import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';
import '../providers/auth_provider.dart';
import 'settings_screen.dart';
import 'signup_screen.dart';
import 'edit_profile_screen.dart';
import '../services/auth_service.dart';

/// The main home screen of the Libertad app. Displays the user's profile
/// information on the first tab and provides navigation to other pages via
/// a bottom navigation bar. Many pages are placeholders for future features.
class HomeScreen extends ConsumerStatefulWidget {
  static const routeName = '/home';
  const HomeScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  // Define the bottom navigation items.
  final List<BottomNavigationBarItem> _items = const [
    BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profil'),
    BottomNavigationBarItem(icon: Icon(Icons.videocam), label: 'Video Chat'),
    BottomNavigationBarItem(icon: Icon(Icons.live_tv), label: 'Live'),
    BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Historique'),
    BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Paramètres'),
  ];

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(authProvider);
    return userAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => Scaffold(
        body: Center(child: Text('Erreur: $err')),
      ),
      data: (user) {
        if (user == null) {
          // If no user, redirect to signup or login
          return const SignupScreen();
        }
        return Scaffold(
          appBar: AppBar(
            title: const Text('Libertad'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                tooltip: 'Modifier le profil',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                  );
                },
              ),
            ],
          ),
          body: IndexedStack(
            index: _selectedIndex,
            children: [
              _buildProfileTab(context, user),
              _buildVideoChatTab(context, user),
              _buildPlaceholderTab('Page Live en cours de développement'),
              _buildPlaceholderTab('Historique des discussions'),
              SettingsScreen(),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) {
              setState(() => _selectedIndex = index);
            },
            items: _items,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Theme.of(context).primaryColor,
            unselectedItemColor: Colors.grey,
          ),
        );
      },
    );
  }

  /// Builds the profile tab showing the user's card with their information.
  Widget _buildProfileTab(BuildContext context, User user) {
    final rating = 3.4; // Placeholder rating
    // Determine the correct URL for the user's avatar. The backend
    // returns a relative path (e.g. `/uploads/avatars/filename.jpg`) so
    // we need to prefix it with the API host. If the avatar URL is
    // already an absolute URL we simply use it as is.
    String? resolvedAvatarUrl;
    if (user.avatarUrl.isNotEmpty) {
      if (user.avatarUrl.startsWith('http')) {
        resolvedAvatarUrl = user.avatarUrl;
      } else {
        final baseUri = Uri.parse(AuthService.baseUrl);
        final origin = '${baseUri.scheme}://${baseUri.host}:${baseUri.port}';
        resolvedAvatarUrl = '$origin${user.avatarUrl}';
      }
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.grey[200],
                        backgroundImage: resolvedAvatarUrl != null
                            ? NetworkImage(resolvedAvatarUrl) as ImageProvider
                            : null,
                        child: resolvedAvatarUrl == null
                            ? const Icon(Icons.person, size: 40, color: Colors.grey)
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  user.nom.isNotEmpty ? user.nom : 'Utilisateur',
                                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.edit, size: 16),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.flag_outlined, size: 16),
                                const SizedBox(width: 4),
                                Text(user.nomFaculte),
                                const Spacer(),
                                const Icon(Icons.circle, color: Colors.green, size: 12),
                                const SizedBox(width: 4),
                                const Text('En ligne', style: TextStyle(color: Colors.green)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.star, size: 16, color: Colors.green),
                                const SizedBox(width: 4),
                                Text(rating.toString()),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user.about.isNotEmpty
                        ? user.about
                        : "Renseignez votre description pour que les autres puissent mieux vous connaître.",
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: user.hashtags.isNotEmpty
                        ? user.hashtags
                            .map((tag) => Chip(
                                  label: Text('#${tag.replaceAll('#', '')}'),
                                  backgroundColor: Colors.blue[50],
                                  labelStyle: const TextStyle(color: Colors.blue),
                                ))
                            .toList()
                        : [
                            const Text('Ajoutez des hashtags pour afficher vos centres d’intérêt.'),
                          ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const EditProfileScreen()),
              );
            },
            child: const Text('Modifier le profil'),
          ),
        ],
      ),
    );
  }

  /// Builds the video chat tab showing a placeholder for the video chat feature.
  Widget _buildVideoChatTab(BuildContext context, User user) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.videocam, size: 48),
                SizedBox(height: 8),
                Text('Glisser pour le chat vidéo'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _filterChip('Genre', Icons.filter_alt),
              const SizedBox(width: 16),
              _filterChip('Pays', Icons.public),
            ],
          ),
        ],
      ),
    );
  }

  /// Returns a simple filter chip used in the video chat page.
  Widget _filterChip(String label, IconData icon) {
    return RawChip(
      label: Text(label),
      avatar: Icon(icon, size: 16, color: Colors.white),
      selected: false,
      showCheckmark: false,
      backgroundColor: Colors.blue,
      labelStyle: const TextStyle(color: Colors.white),
      onSelected: (_) {},
    );
  }

  /// Builds a placeholder tab with a message indicating future development.
  Widget _buildPlaceholderTab(String message) {
    return Center(
      child: Text(message),
    );
  }
}