/// Rôle choisi à l'inscription : le client aménage et loue, le vendeur gère le stock et les catalogues.
enum UserRole {
  client('Client', 'Je veux aménager ma pièce, acheter des meubles et louer des décors de fête.'),
  seller('Vendeur', 'Je gère le stock et les catalogues : meubles à vendre et décors à louer.');

  final String label;
  final String description;
  const UserRole(this.label, this.description);

  bool get isSeller => this == UserRole.seller;

  /// Un rôle inconnu ou absent (anciens comptes) donne « client ».
  static UserRole fromName(String? name) =>
      UserRole.values.firstWhere((r) => r.name == name, orElse: () => UserRole.client);
}

/// Modèle de l'utilisateur connecté (indépendant de Firebase).
class AppUser {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final bool emailVerified;
  final bool isGoogleAccount;
  final UserRole role;

  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.emailVerified = false,
    this.isGoogleAccount = false,
    this.role = UserRole.client,
  });

  /// Initiales affichées quand il n'y a pas de photo de profil.
  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return email.isNotEmpty ? email[0].toUpperCase() : '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  AppUser copyWith({String? displayName, String? photoUrl, bool? emailVerified, UserRole? role}) {
    return AppUser(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      emailVerified: emailVerified ?? this.emailVerified,
      isGoogleAccount: isGoogleAccount,
      role: role ?? this.role,
    );
  }

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'email': email,
    'displayName': displayName,
    'photoUrl': photoUrl,
    'role': role.name,
  };

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
    uid: map['uid'] as String,
    email: map['email'] as String? ?? '',
    displayName: map['displayName'] as String? ?? '',
    photoUrl: map['photoUrl'] as String?,
    role: UserRole.fromName(map['role'] as String?),
  );
}
