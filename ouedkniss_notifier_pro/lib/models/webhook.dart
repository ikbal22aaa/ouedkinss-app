class Webhook {
  final int? id;
  final String nom;
  final String url;
  final String? method;
  final String? enTetes;
  final bool actif;
  final String dateCreation;
  final int? utilisateurId;

  Webhook({
    this.id,
    required this.nom,
    required this.url,
    this.method = 'POST',
    this.enTetes,
    this.actif = true,
    String? dateCreation,
    this.utilisateurId,
  }) : dateCreation = dateCreation ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'url': url,
      'method': method,
      'en_tetes': enTetes,
      'actif': actif ? 1 : 0,
      'date_creation': dateCreation,
      'utilisateur_id': utilisateurId,
    };
  }

  factory Webhook.fromMap(Map<String, dynamic> map) {
    return Webhook(
      id: map['id'] as int?,
      nom: map['nom'] as String,
      url: map['url'] as String,
      method: map['method'] as String?,
      enTetes: map['en_tetes'] as String?,
      actif: map['actif'] == 1,
      dateCreation: map['date_creation'] as String?,
      utilisateurId: map['utilisateur_id'] as int?,
    );
  }
}
