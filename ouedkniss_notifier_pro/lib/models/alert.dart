class Alert {
  final int? id;
  final String titre;
  final String motCle;
  final String? categorie;
  final String? wilaya;
  final double? prixMin;
  final double? prixMax;
  final String? etat;
  final bool actif;
  final String dateCreation;
  final int? utilisateurId;

  Alert({
    this.id,
    required this.titre,
    required this.motCle,
    this.categorie,
    this.wilaya,
    this.prixMin,
    this.prixMax,
    this.etat,
    this.actif = true,
    String? dateCreation,
    this.utilisateurId,
  }) : dateCreation = dateCreation ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titre': titre,
      'mot_cle': motCle,
      'categorie': categorie,
      'wilaya': wilaya,
      'prix_min': prixMin,
      'prix_max': prixMax,
      'etat': etat,
      'actif': actif ? 1 : 0,
      'date_creation': dateCreation,
      'utilisateur_id': utilisateurId,
    };
  }

  factory Alert.fromMap(Map<String, dynamic> map) {
    return Alert(
      id: map['id'] as int?,
      titre: map['titre'] as String,
      motCle: map['mot_cle'] as String,
      categorie: map['categorie'] as String?,
      wilaya: map['wilaya'] as String?,
      prixMin: (map['prix_min'] as num?)?.toDouble(),
      prixMax: (map['prix_max'] as num?)?.toDouble(),
      etat: map['etat'] as String?,
      actif: map['actif'] == 1,
      dateCreation: map['date_creation'] as String?,
      utilisateurId: map['utilisateur_id'] as int?,
    );
  }
}
