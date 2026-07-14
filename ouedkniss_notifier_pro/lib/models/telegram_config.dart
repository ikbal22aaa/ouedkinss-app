class TelegramConfig {
  final int? id;
  final String botToken;
  final String chatId;
  final bool notificationsActivees;
  final String? filtreCategories;
  final String dateCreation;
  final int? utilisateurId;

  TelegramConfig({
    this.id,
    required this.botToken,
    required this.chatId,
    this.notificationsActivees = true,
    this.filtreCategories,
    String? dateCreation,
    this.utilisateurId,
  }) : dateCreation = dateCreation ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bot_token': botToken,
      'chat_id': chatId,
      'notifications_activees': notificationsActivees ? 1 : 0,
      'filtre_categories': filtreCategories,
      'date_creation': dateCreation,
      'utilisateur_id': utilisateurId,
    };
  }

  factory TelegramConfig.fromMap(Map<String, dynamic> map) {
    return TelegramConfig(
      id: map['id'] as int?,
      botToken: map['bot_token'] as String,
      chatId: map['chat_id'] as String,
      notificationsActivees: map['notifications_activees'] == 1,
      filtreCategories: map['filtre_categories'] as String?,
      dateCreation: map['date_creation'] as String?,
      utilisateurId: map['utilisateur_id'] as int?,
    );
  }
}
