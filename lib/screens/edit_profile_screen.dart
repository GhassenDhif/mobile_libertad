import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';
import '../providers/auth_provider.dart';
import 'languages_screen.dart';

/// Screen for editing the user’s profile. This page allows the user
/// to update their photos, about text, hashtags, languages and basic
/// info such as name and faculty. The design takes inspiration from
/// reference screenshots provided by the user.
class EditProfileScreen extends ConsumerStatefulWidget {
  static const routeName = '/edit-profile';
  const EditProfileScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late TextEditingController _aboutController;
  late List<String> _photos;
  late List<String> _hashtags;
  late Set<String> _languages;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).value;
    _aboutController = TextEditingController(text: user?.about ?? '');
    _photos = List<String>.from(user?.photos ?? []);
    _hashtags = List<String>.from(user?.hashtags ?? []);
    _languages = user?.languages.toSet() ?? {};
  }

  @override
  void dispose() {
    _aboutController.dispose();
    super.dispose();
  }

  /// Handles saving the edited profile. It constructs a new [User]
  /// instance with the updated fields and delegates the persistence to
  /// [AuthNotifier.updateProfile].
  Future<void> _onSave() async {
    final user = ref.read(authProvider).value;
    if (user == null) return;
    setState(() => _saving = true);
    final updated = User(
      id: user.id,
      nom: user.nom,
      prenom: user.prenom,
      email: user.email,
      numeroTele: user.numeroTele,
      dateNaissance: user.dateNaissance,
      nomFaculte: user.nomFaculte,
      avatarUrl: user.avatarUrl,
      verified: user.verified,
      about: _aboutController.text.trim(),
      hashtags: _hashtags,
      languages: _languages.toList(),
      photos: _photos,
    );
    try {
      await ref.read(authProvider.notifier).updateProfile(updated);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Prompts the user to enter a new hashtag. If provided, the tag
  /// (without leading '#') is added to the local list.
  Future<void> _addHashtag() async {
    final controller = TextEditingController();
    final result = await showDialog<String?>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ajouter un hashtag'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Entrez un hashtag (sans #)',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(controller.text.trim()),
              child: const Text('Ajouter'),
            ),
          ],
        );
      },
    );
    if (result != null && result.isNotEmpty) {
      setState(() {
        // Avoid duplicates by checking case-insensitive equality
        final tag = result.startsWith('#') ? result.substring(1) : result;
        if (!_hashtags.map((e) => e.toLowerCase()).contains(tag.toLowerCase())) {
          _hashtags.add(tag);
        }
      });
    }
  }

  /// Deletes a hashtag at the given index.
  void _removeHashtag(int index) {
    setState(() {
      _hashtags.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).value;
    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Modifier mon profil'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _onSave,
            child: _saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Enregistrer'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photos section with a progress indicator style header
            if (true) ...[
              // Show a small banner reminding the user to upload photos
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: const [
                    Icon(Icons.info_outline, color: Colors.orange),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Merci de télécharger 1 autre photo ou vidéo pour pouvoir consulter tout le contenu des profils des autres personnes.',
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 110,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: 3,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    // Show existing photo if available; otherwise show add button
                    if (index < _photos.length) {
                      final url = _photos[index];
                      return Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 90,
                              height: 110,
                              color: Colors.grey[300],
                              child: url.isNotEmpty
                                  ? Image.network(url, fit: BoxFit.cover)
                                  : const Icon(Icons.image, size: 40, color: Colors.grey),
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: InkWell(
                              onTap: () {
                                setState(() => _photos.removeAt(index));
                              },
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(4),
                                child: const Icon(Icons.close, color: Colors.white, size: 14),
                              ),
                            ),
                          ),
                        ],
                      );
                    } else {
                      return GestureDetector(
                        onTap: () {
                          // In a real app this would trigger image selection. Here we
                          // simply add a placeholder entry.
                          setState(() {
                            _photos.add('');
                          });
                        },
                        child: Container(
                          width: 90,
                          height: 110,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[400]!),
                          ),
                          child: const Center(
                            child: Icon(Icons.add, size: 32, color: Colors.grey),
                          ),
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
            const SizedBox(height: 24),
            // About section
            const Text(
              'À propos de moi',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TextField(
                    controller: _aboutController,
                    maxLines: 4,
                    maxLength: 500,
                    decoration: const InputDecoration(
                      hintText: 'Parlez de vous...',
                      border: InputBorder.none,
                      counterText: '',
                    ),
                  ),
                  Text(
                    '${_aboutController.text.length}/500',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Hashtags section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Mes hashtags',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                  onPressed: _addHashtag,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_hashtags.isEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.tag, color: Colors.blue),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Indique tes centres d’intérêt avec des hashtags !',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (int i = 0; i < _hashtags.length; i++)
                    Chip(
                      label: Text('#${_hashtags[i]}'),
                      backgroundColor: Colors.blue[50],
                      labelStyle: const TextStyle(color: Colors.blue),
                      onDeleted: () => _removeHashtag(i),
                    ),
                ],
              ),
            const SizedBox(height: 24),
            // Languages section
            InkWell(
              onTap: () async {
                // Navigate to languages screen; when it pops, refresh state
                await Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LanguagesScreen()),
                );
                // After returning, update languages from provider
                final newUser = ref.read(authProvider).value;
                setState(() {
                  _languages = newUser?.languages.toSet() ?? {};
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.language, color: Colors.blue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _languages.isNotEmpty ? _languages.join(', ') : 'Choisir une langue',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Basic info section: Name and faculty/country (non-editable here)
            const Text(
              'Mes infos',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: Text(user.nom),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      // In a full implementation the user could edit their
                      // display name here. For now, we do nothing.
                    },
                  ),
                  const Divider(height: 0),
                  ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: Text(user.nomFaculte.isNotEmpty ? user.nomFaculte : 'Tunisia'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      // In a full implementation the user could change their
                      // location here. For now, we do nothing.
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}