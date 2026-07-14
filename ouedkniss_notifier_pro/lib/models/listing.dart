class Listing {
  final int? id;
  final String titre;
  final double prix;
  final String? description;
  final String categorie;
  final String? wilaya;
  final String? commune;
  final String? etat;
  final String? imageUrl;
  final String sourceUrl;
  final String dateAnnonce;
  final int? alerteId;
  final bool vu;

  Listing({
    this.id,
    required this.titre,
    required this.prix,
    this.description,
    required this.categorie,
    this.wilaya,
    this.commune,
    this.etat,
    this.imageUrl,
    required this.sourceUrl,
    String? dateAnnonce,
    this.alerteId,
    this.vu = false,
  }) : dateAnnonce = dateAnnonce ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titre': titre,
      'prix': prix,
      'description': description,
      'categorie': categorie,
      'wilaya': wilaya,
      'commune': commune,
      'etat': etat,
      'image_url': imageUrl,
      'source_url': sourceUrl,
      'date_annonce': dateAnnonce,
      'alerte_id': alerteId,
      'vu': vu ? 1 : 0,
    };
  }

  factory Listing.fromMap(Map<String, dynamic> map) {
    return Listing(
      id: map['id'] as int?,
      titre: map['titre'] as String,
      prix: (map['prix'] as num).toDouble(),
      description: map['description'] as String?,
      categorie: map['categorie'] as String,
      wilaya: map['wilaya'] as String?,
      commune: map['commune'] as String?,
      etat: map['etat'] as String?,
      imageUrl: map['image_url'] as String?,
      sourceUrl: map['source_url'] as String,
      dateAnnonce: map['date_annonce'] as String?,
      alerteId: map['alerte_id'] as int?,
      vu: map['vu'] == 1,
    );
  }
}
