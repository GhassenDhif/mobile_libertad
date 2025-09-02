import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:intl/intl.dart';

import '../providers/auth_provider.dart';
import 'login_screen.dart';
import 'otp_screen.dart';
import 'profile_screen.dart';
import 'home_screen.dart';

/// Signup screen where new users can register an account.
class SignupScreen extends ConsumerStatefulWidget {
  static const routeName = '/signup';

  const SignupScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _emailController = TextEditingController();
  final _numeroTeleController = TextEditingController();
  final _nomFaculteController = TextEditingController();
  final _passwordController = TextEditingController();
  DateTime? _selectedDate;
  bool _isLoading = false;
   List<String> kFacultyAbbr = <String>[
    // Ajoute/édite ta liste ici
    'ESPRIT', 'ENIT', 'ENSI', 'INSAT', 'ENIS', 'ENISO', 'ENIG', 'ENIB', 'ENIM',
    'IHEC', 'ISG', 'ISAMM', 'FST', 'FSJEG', 'FSEGS', 'ISIMM',
  ];
   List<String> kAllowedEmailDomains = <String>[
    // Ajoute/édite ta liste ici
    'gmail.com', 'yahoo.com', 'outlook.com', 'hotmail.com',
    'esprit.tn', 'insat.rnu.tn', 'enit.rnu.tn', 'ensi-uma.tn',
    'ihec.rnu.tn', 'isamm.uma.tn',
  ];

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _numeroTeleController.dispose();
    _nomFaculteController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _selectedDate ?? DateTime(now.year - 18, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 100),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _onSignupPressed() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner votre date de naissance')),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      final response = await ref.read(authProvider.notifier).signUp(
        nom: _nomController.text.trim(),
        prenom: _prenomController.text.trim(),
        email: _emailController.text.trim(),
        numeroTele: _numeroTeleController.text.trim(),
        dateNaissance: _selectedDate!,
        nomFaculte: _nomFaculteController.text.trim(),
        password: _passwordController.text.trim(),
      );
      final needsVerification = response['needsVerification'] as bool? ?? false;
      if (needsVerification) {
        // Navigate to OTP screen with email
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed(
          OtpScreen.routeName,
          arguments: _emailController.text.trim(),
        );
      } else {
        // If the signup immediately logged the user in, go to the home screen
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed(HomeScreen.routeName);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }



  Future<String?> showFacultyPicker(BuildContext context, {String? initial}) {
    final searchCtrl = TextEditingController(text: '');
    final all = List<String>.of(kFacultyAbbr)..sort();

    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 12, right: 12,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 12,
              top: 8,
            ),
            child: StatefulBuilder(
              builder: (ctx, setModalState) {
                List<String> filtered() {
                  final q = searchCtrl.text.trim().toLowerCase();
                  if (q.isEmpty) return all;
                  return all.where((s) => s.toLowerCase().contains(q)).toList();
                }

                final results = filtered();

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: searchCtrl,
                      autofocus: true,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Rechercher une abréviation…',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => setModalState(() {}),
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 420),
                      child: results.isEmpty
                          ? const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Aucun résultat'),
                      )
                          : ListView.separated(
                        shrinkWrap: true,
                        itemCount: results.length,
                        separatorBuilder: (_, __) =>
                        const Divider(height: 1),
                        itemBuilder: (ctx, i) {
                          final item = results[i];
                          return ListTile(
                            title: Text(item),
                            onTap: () => Navigator.pop(ctx, item),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }



  Future<String?> showEmailDomainPicker(BuildContext context, {String? initial}) {
    final all = List<String>.of(kAllowedEmailDomains)..sort();
    final searchCtrl = TextEditingController(
      // Pré-remplir la recherche avec la partie domaine déjà tapée (après @)
      text: () {
        final v = (initial ?? '').trim();
        final i = v.indexOf('@');
        return i >= 0 ? v.substring(i + 1) : '';
      }(),
    );

    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 12, right: 12,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 12,
              top: 8,
            ),
            child: StatefulBuilder(
              builder: (ctx, setModalState) {
                List<String> filtered() {
                  final q = searchCtrl.text.trim().toLowerCase();
                  if (q.isEmpty) return all;
                  return all.where((d) => d.toLowerCase().contains(q)).toList();
                }

                final results = filtered();

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: searchCtrl,
                      autofocus: true,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Rechercher un domaine…',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => setModalState(() {}),
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 420),
                      child: results.isEmpty
                          ? const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Aucun domaine trouvé'),
                      )
                          : ListView.separated(
                        shrinkWrap: true,
                        itemCount: results.length,
                        separatorBuilder: (_, __) =>
                        const Divider(height: 1),
                        itemBuilder: (_, i) {
                          final item = results[i];
                          return ListTile(
                            leading: const Icon(Icons.alternate_email),
                            title: Text('@$item'),
                            onTap: () => Navigator.pop(ctx, item),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

// Fusionne l'email actuel avec le domaine choisi
  String mergeEmailWithDomain(String current, String domain) {
    final v = current.trim();
    final at = v.indexOf('@');
    final local = at >= 0 ? v.substring(0, at) : v;
    return '$local@$domain'; // 'local' reste tel quel, on remplace/ajoute le domaine
  }

// Valide que le domaine de l'email est dans la liste autorisée
  String? allowedDomainOnly(String? value, List<String> allowed) {
    final v = (value ?? '').trim();
    final at = v.indexOf('@');
    if (at < 0) return 'Email invalide';
    final domain = v.substring(at + 1).toLowerCase();
    if (!allowed.contains(domain)) {
      return 'Choisissez un domaine autorisé';
    }
    return null;
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Créer un compte')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nomController,
                  decoration: const InputDecoration(labelText: 'Nom'),
                  validator: (value) => RequiredValidator(errorText: 'Nom requis').call(value),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _prenomController,
                  decoration: const InputDecoration(labelText: 'Prénom'),
                  validator: (value) => RequiredValidator(errorText: 'Prénom requis').call(value),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.alternate_email),
                      tooltip: 'Choisir un domaine',
                      onPressed: () async {
                        final picked = await showEmailDomainPicker(
                          context,
                          initial: _emailController.text,
                        );
                        if (picked != null) {
                          _emailController.text =
                              mergeEmailWithDomain(_emailController.text, picked);
                        }
                      },
                    ),
                  ),
                  // Pas d'espaces dans l'email
                  inputFormatters: [
                    FilteringTextInputFormatter.deny(RegExp(r'\s')),
                  ],
                  validator: (value) {
                    // Validations de base
                    final baseError = MultiValidator([
                      RequiredValidator(errorText: 'Email requis'),
                      EmailValidator(errorText: 'Email invalide'),
                    ]).call(value);
                    if (baseError != null) return baseError;

                    // Restriction au(x) domaine(s) autorisé(s)
                    return allowedDomainOnly(value, kAllowedEmailDomains);
                  },
                ),

                const SizedBox(height: 12),
                TextFormField(
                  controller: _numeroTeleController, // ne contient QUE les 8 chiffres
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Numéro de téléphone',
                    prefixText: '+216 ', // affiché mais pas dans le controller
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(8),
                  ],
                  validator: (value) => MultiValidator([
                    RequiredValidator(errorText: 'Téléphone requis'),
                    PatternValidator(r'^\d{8}$', errorText: 'Entrez les 8 chiffres'),
                  ]).call(value),
                ),

                const SizedBox(height: 12),
                InkWell(
                  onTap: _pickDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date de naissance',
                      border: OutlineInputBorder(),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedDate != null
                              ? DateFormat('yyyy-MM-dd').format(_selectedDate!)
                              : 'Sélectionner',
                        ),
                        const Icon(Icons.calendar_today),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nomFaculteController,
                  decoration: InputDecoration(
                    labelText: 'Nom de la faculté',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.school_outlined),
                      tooltip: 'Choisir une abréviation',
                      onPressed: () async {
                        final picked = await showFacultyPicker(
                          context,
                          initial: _nomFaculteController.text,
                        );
                        if (picked != null) {
                          // Si tu es dans un StatefulWidget, tu peux faire setState si besoin.
                          _nomFaculteController.text = picked;
                        }
                      },
                    ),
                  ),
                  validator: (value) =>
                      RequiredValidator(errorText: 'Nom de la faculté requis').call(value),
                ),

                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(labelText: 'Mot de passe'),
                  obscureText: true,
                  validator: (value) => MinLengthValidator(8, errorText: 'Minimum 8 caractères').call(value),
                ),
                const SizedBox(height: 24),
                _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _onSignupPressed,
                        child: const Text('Créer le compte'),
                      ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => Navigator.of(context).pushReplacementNamed(LoginScreen.routeName),
                  child: const Text('Déjà un compte ? Se connecter'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}