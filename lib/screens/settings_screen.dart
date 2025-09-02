import 'package:flutter/material.dart';

/// A simple settings page inspired by the reference screenshots. The
/// settings are organised into sections such as Activity, Account &
/// Security, Notifications, Security and Preferences. Each item is a
/// [ListTile] or [SwitchListTile] with placeholder behaviour.
class SettingsScreen extends StatefulWidget {
  static const routeName = '/settings';
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Toggle values for various switch settings. In a real app these
  // settings would be persisted to storage or sent to a backend.
  bool _notificationsEnabled = true;
  bool _marketingEnabled = true;
  bool _showOnlineStatus = true;
  bool _notifyFollowers = true;
  bool _allowBackgroundChat = true;
  bool _matchLiveHosts = true;
  bool _autoStartLiveHost = false;
  bool _hideGender = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _buildSectionHeader('Activité'),
          _buildSimpleTile(context, 'Mes Gemmes', onTap: () {}),
          _buildSimpleTile(context, 'Mes Items', onTap: () {}),
          _buildSimpleTile(context, 'Abonnements', onTap: () {}),
          _buildSimpleTile(context, 'Utilisateurs bloqués', onTap: () {}),
          const Divider(),
          _buildSectionHeader('Compte et sécurité'),
          _buildSimpleTile(context, 'Email', subtitle: 'Saisis ton adresse e‑mail', onTap: () {}),
          _buildSimpleTile(context, 'Verrouillage du code d’accès', onTap: () {}),
          _buildSimpleTile(context, 'Paramètres du compte', onTap: () {}),
          const Divider(),
          _buildSectionHeader('Notifications'),
          SwitchListTile(
            title: const Text('Notifications activées'),
            value: _notificationsEnabled,
            onChanged: (val) => setState(() => _notificationsEnabled = val),
          ),
          SwitchListTile(
            title: const Text('Notification de marketing'),
            value: _marketingEnabled,
            onChanged: (val) => setState(() => _marketingEnabled = val),
          ),
          SwitchListTile(
            title: const Text('Notifie mon statut en ligne à mes abonnés'),
            subtitle: const Text(
              "Tu peux indiquer à tes abonnés quand tu es en ligne et recevoir une notification lorsque les utilisateurs que tu suis sont en ligne.",
            ),
            value: _showOnlineStatus,
            onChanged: (val) => setState(() => _showOnlineStatus = val),
          ),
          SwitchListTile(
            title: const Text('Reçois des notifications lorsque d’autres personnes te suivent'),
            value: _notifyFollowers,
            onChanged: (val) => setState(() => _notifyFollowers = val),
          ),
          const Divider(),
          _buildSectionHeader('Sécurité'),
          _buildSimpleTile(context, 'Conseils de Sécurité', onTap: () {}),
          _buildSimpleTile(context, 'Ressources de sécurité', onTap: () {}),
          _buildSimpleTile(context, 'Règles de la communauté', onTap: () {}),
          const Divider(),
          _buildSectionHeader('Préférences'),
          SwitchListTile(
            title: const Text('Continue à discuter même en quittant l’appli'),
            value: _allowBackgroundChat,
            onChanged: (val) => setState(() => _allowBackgroundChat = val),
          ),
          SwitchListTile(
            title: const Text('Match avec des hôtes Live dans un chat vidéo'),
            value: _matchLiveHosts,
            onChanged: (val) => setState(() => _matchLiveHosts = val),
          ),
          SwitchListTile(
            title: const Text('Démarre automatiquement lors d’un match avec des hôtes de Live dans Chat vidéo'),
            value: _autoStartLiveHost,
            onChanged: (val) => setState(() => _autoStartLiveHost = val),
          ),
          SwitchListTile(
            title: const Text('Masquer le genre de ton profil'),
            value: _hideGender,
            onChanged: (val) => setState(() => _hideGender = val),
          ),
          const Divider(),
          _buildSectionHeader('Services'),
          _buildSimpleTile(context, 'À propos de Libertad', onTap: () {
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AboutScreen()));
          }),
          _buildSimpleTile(context, 'Centre de confidentialité', onTap: () {}),
          _buildSimpleTile(context, 'Aide', onTap: () {}),
          const Divider(),
          _buildSimpleTile(
            context,
            'Déconnexion',
            textColor: Colors.red,
            onTap: () {
              // Pop back to previous screen; actual logout happens in auth provider.
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  /// Builds a section header with the given title.
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  /// Builds a simple [ListTile] with an optional subtitle. Used for
  /// navigation to other screens or placeholder actions.
  Widget _buildSimpleTile(BuildContext context, String title,
      {String? subtitle, Color? textColor, VoidCallback? onTap}) {
    return ListTile(
      title: Text(title, style: TextStyle(color: textColor ?? Colors.black)),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

/// A placeholder screen for the "About" page of Libertad. In a real
/// application this would provide information about the app version,
/// policies and acknowledgements similar to the reference screenshots.
class AboutScreen extends StatelessWidget {
  const AboutScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('À propos de Libertad')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Libertad 1.0.0',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
                'Libertad te connecte à un monde sans frontières. Libertad rassemble les gens, qu’ils soient séparés par leur pays, leurs cultures ou encore leur langue, et aide à faire de nouvelles rencontres. Les logos Libertad sont des Marques déposées. Tous droits réservés. Libertad a été conçu à l’aide de logiciels open source.'),
            SizedBox(height: 24),
            Text('Licence logiciel open source', style: TextStyle(color: Colors.blue)),
            SizedBox(height: 16),
            Text('J’accepte les conditions d’utilisation', style: TextStyle(color: Colors.blue)),
            SizedBox(height: 16),
            Text('Politique de Confidentialité', style: TextStyle(color: Colors.blue)),
            SizedBox(height: 16),
            Text('Politique d’utilisation des cookies', style: TextStyle(color: Colors.blue)),
            SizedBox(height: 16),
            Text('Propriété intellectuelle', style: TextStyle(color: Colors.blue)),
            SizedBox(height: 16),
            Text('Gérer les abonnements', style: TextStyle(color: Colors.blue)),
          ],
        ),
      ),
    );
  }
}