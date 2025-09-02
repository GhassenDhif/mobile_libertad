import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';
import '../providers/auth_provider.dart';

/// Screen allowing the user to select their preferred languages. The
/// available languages are defined in [_availableLanguages]. Selections
/// are saved locally via [AuthNotifier.updateProfile] when the user
/// taps the save button.
class LanguagesScreen extends ConsumerStatefulWidget {
  static const routeName = '/languages';
  const LanguagesScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<LanguagesScreen> createState() => _LanguagesScreenState();
}

class _LanguagesScreenState extends ConsumerState<LanguagesScreen> {
  // A static list of languages that can be selected. This could be
  // expanded or loaded dynamically in a real application.
  final List<String> _availableLanguages = const [
    'Français',
    'العربية',
    'English',
    'Español',
    'Deutsch',
    '中文',
  ];

  late Set<String> _selected;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Initialize selected languages from the current user state. We use
    // ref.read inside initState since there is no build context yet.
    final user = ref.read(authProvider).value;
    _selected = user?.languages.toSet() ?? {};
  }

  Future<void> _saveLanguages() async {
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
      about: user.about,
      hashtags: user.hashtags,
      languages: _selected.toList(),
      photos: user.photos,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Langues préférées'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _availableLanguages.length,
              itemBuilder: (context, index) {
                final lang = _availableLanguages[index];
                return CheckboxListTile(
                  title: Text(lang),
                  value: _selected.contains(lang),
                  onChanged: (bool? selected) {
                    setState(() {
                      if (selected == true) {
                        _selected.add(lang);
                      } else {
                        _selected.remove(lang);
                      }
                    });
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: _saving
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _saveLanguages,
                    child: const Text('Enregistrer'),
                  ),
          ),
        ],
      ),
    );
  }
}