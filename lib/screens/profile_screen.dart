import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:intl/intl.dart';

import '../models/user.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';

/// Screen that shows the current user's profile and allows editing.
class ProfileScreen extends ConsumerStatefulWidget {
  static const routeName = '/profile';
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomController;
  late TextEditingController _prenomController;
  late TextEditingController _emailController;
  late TextEditingController _numeroTeleController;
  late TextEditingController _nomFaculteController;
  DateTime? _dateNaissance;
  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with empty strings; actual values are set in didChangeDependencies.
    _nomController = TextEditingController();
    _prenomController = TextEditingController();
    _emailController = TextEditingController();
    _numeroTeleController = TextEditingController();
    _nomFaculteController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final authState = ref.watch(authProvider);
    authState.whenOrNull(
      data: (user) {
        if (user != null && !_isEditing) {
          _nomController.text = user.nom;
          _prenomController.text = user.prenom;
          _emailController.text = user.email;
          _numeroTeleController.text = user.numeroTele;
          _nomFaculteController.text = user.nomFaculte;
          _dateNaissance = user.dateNaissance;
        }
      },
    );
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _numeroTeleController.dispose();
    _nomFaculteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _dateNaissance ?? DateTime(now.year - 18);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 100),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        _dateNaissance = picked;
      });
    }
  }

  Future<void> _onSavePressed() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dateNaissance == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Date de naissance requise')), 
      );
      return;
    }
    final currentUser = ref.read(authProvider).value;
    if (currentUser == null) return;
    setState(() {
      _isSaving = true;
    });
    try {
      final updated = User(
        id: currentUser.id,
        nom: _nomController.text.trim(),
        prenom: _prenomController.text.trim(),
        email: _emailController.text.trim(),
        numeroTele: _numeroTeleController.text.trim(),
        dateNaissance: _dateNaissance!,
        nomFaculte: _nomFaculteController.text.trim(),
        avatarUrl: currentUser.avatarUrl,
        verified: currentUser.verified,
      );
      await ref.read(authProvider.notifier).updateProfile(updated);
      setState(() {
        _isEditing = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _onLogoutPressed() async {
    await ref.read(authProvider.notifier).logout();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    return authState.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => Scaffold(
        body: Center(child: Text('Erreur: $err')),
      ),
      data: (user) {
        if (user == null) {
          return Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pushReplacementNamed(LoginScreen.routeName),
                child: const Text('Se connecter'),
              ),
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: const Text('Profil'),
            actions: [
              IconButton(
                onPressed: _onLogoutPressed,
                icon: const Icon(Icons.logout),
                tooltip: 'Déconnexion',
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nomController,
                    decoration: const InputDecoration(labelText: 'Nom'),
                    enabled: _isEditing,
                    validator: _isEditing
                        ? (value) => RequiredValidator(errorText: 'Nom requis').call(value)
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _prenomController,
                    decoration: const InputDecoration(labelText: 'Prénom'),
                    enabled: _isEditing,
                    validator: _isEditing
                        ? (value) => RequiredValidator(errorText: 'Prénom requis').call(value)
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                    enabled: false,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _numeroTeleController,
                    decoration: const InputDecoration(labelText: 'Téléphone'),
                    keyboardType: TextInputType.phone,
                    enabled: _isEditing,
                    validator: _isEditing
                        ? (value) => MultiValidator([
                            RequiredValidator(errorText: 'Téléphone requis'),
                            PatternValidator(r'^\+?\d{6,20}\$', errorText: 'Numéro invalide'),
                          ]).call(value)
                        : null,
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _isEditing ? _pickDate : null,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date de naissance',
                        border: OutlineInputBorder(),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _dateNaissance != null
                                ? DateFormat('yyyy-MM-dd').format(_dateNaissance!)
                                : '-',
                          ),
                          if (_isEditing) const Icon(Icons.calendar_today),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nomFaculteController,
                    decoration: const InputDecoration(labelText: 'Nom de la faculté'),
                    enabled: _isEditing,
                    validator: _isEditing
                        ? (value) => RequiredValidator(errorText: 'Nom de la faculté requis').call(value)
                        : null,
                  ),
                  const SizedBox(height: 24),
                  if (_isEditing)
                    _isSaving
                        ? const CircularProgressIndicator()
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              ElevatedButton(
                                onPressed: _onSavePressed,
                                child: const Text('Enregistrer'),
                              ),
                              OutlinedButton(
                                onPressed: () {
                                  setState(() {
                                    _isEditing = false;
                                    // reset fields to original values
                                    _nomController.text = user.nom;
                                    _prenomController.text = user.prenom;
                                    _numeroTeleController.text = user.numeroTele;
                                    _nomFaculteController.text = user.nomFaculte;
                                    _dateNaissance = user.dateNaissance;
                                  });
                                },
                                child: const Text('Annuler'),
                              ),
                            ],
                          )
                  else
                    ElevatedButton(
                      onPressed: () {
                        setState(() => _isEditing = true);
                      },
                      child: const Text('Modifier'),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}