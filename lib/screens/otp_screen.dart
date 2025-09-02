import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:form_field_validator/form_field_validator.dart';

import '../providers/auth_provider.dart';
// Removed unused import of ProfileScreen.
import 'home_screen.dart';

/// Screen that allows the user to enter an OTP code to verify their email.
/// The email to verify must be passed via the [Route] arguments as a String.
class OtpScreen extends ConsumerStatefulWidget {
  static const routeName = '/otp';

  const OtpScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  bool _isLoading = false;
  late String _email;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String) {
      _email = args;
    } else {
      _email = '';
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _onVerifyPressed() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(authProvider.notifier).verifyOtp(_email, _codeController.text.trim());
      if (!mounted) return;
      // After verification, direct the user to the home screen which
      // contains the profile and other tabs.
      Navigator.of(context).pushReplacementNamed(HomeScreen.routeName);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vérifier votre email')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Un code a été envoyé à $_email. Veuillez le saisir ci‑dessous.'),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _codeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Code OTP'),
                  validator: MultiValidator([
                    RequiredValidator(errorText: 'Code requis'),
                    PatternValidator(r'^\d{6}\$', errorText: 'Le code doit comporter 6 chiffres'),
                  ]),
                ),
                const SizedBox(height: 24),
                _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _onVerifyPressed,
                        child: const Text('Vérifier'),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}