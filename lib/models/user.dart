/// Model representing the authenticated user.
///
/// This class mirrors the structure returned from the Node.js backend and
/// provides convenience methods for serialising and deserialising JSON.
class User {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  final String numeroTele;
  final DateTime dateNaissance;
  final String nomFaculte;
  final String avatarUrl;
  final bool verified;
  // Additional profile fields for a richer user profile
  final String about;
  final List<String> hashtags;
  final List<String> languages;
  final List<String> photos;

  User({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.numeroTele,
    required this.dateNaissance,
    required this.nomFaculte,
    required this.avatarUrl,
    required this.verified,
    this.about = '',
    List<String>? hashtags,
    List<String>? languages,
    List<String>? photos,
  })  : hashtags = hashtags ?? const [],
        languages = languages ?? const [],
        photos = photos ?? const [];

  /// Creates a [User] from a JSON map.
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      nom: json['nom'] as String? ?? '',
      prenom: json['prenom'] as String? ?? '',
      email: json['email'] as String? ?? '',
      numeroTele: json['numeroTele'] as String? ?? '',
      dateNaissance: json['dateNaissance'] != null
          ? DateTime.parse(json['dateNaissance'] as String)
          : DateTime.now(),
      nomFaculte: json['nomFaculte'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String? ?? '',
      verified: json['verified'] as bool? ?? false,
      about: json['about'] as String? ?? '',
      hashtags: (json['hashtags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      languages: (json['languages'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      photos: (json['photos'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }

  /// Converts the [User] to a JSON map. Only properties that are likely
  /// accepted by the backend for updating user information are included.
  Map<String, dynamic> toJson() => {
        'id': id,
        'nom': nom,
        'prenom': prenom,
        'email': email,
        'numeroTele': numeroTele,
        'dateNaissance': dateNaissance.toIso8601String(),
        'nomFaculte': nomFaculte,
        'avatarUrl': avatarUrl,
        'verified': verified,
        'about': about,
        'hashtags': hashtags,
        'languages': languages,
        'photos': photos,
      };
}