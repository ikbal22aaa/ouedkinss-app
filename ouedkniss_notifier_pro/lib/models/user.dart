class User {
  final int? id;
  final String nomComplet;
  final String email;
  final String password;
  final String? telephone;
  final String sexe;
  final String dateInscription;
  final String role;

  User({
    this.id,
    required this.nomComplet,
    required this.email,
    required this.password,
    this.telephone,
    required this.sexe,
    String? dateInscription,
    this.role = 'user',
  }) : dateInscription = dateInscription ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom_complet': nomComplet,
      'email': email,
      'password': password,
      'telephone': telephone,
      'sexe': sexe,
      'date_inscription': dateInscription,
      'role': role,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      nomComplet: map['nom_complet'] as String,
      email: map['email'] as String,
      password: map['password'] as String,
      telephone: map['telephone'] as String?,
      sexe: map['sexe'] as String,
      dateInscription: map['date_inscription'] as String?,
      role: map['role'] as String? ?? 'user',
    );
  }
}
