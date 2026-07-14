import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/webhook.dart';
import '../models/telegram_config.dart';
import '../services/database_service.dart';

class SettingsScreen extends StatefulWidget {
  final User? currentUser;
  final VoidCallback? onLogin;

  const SettingsScreen({super.key, this.currentUser, this.onLogin});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  List<Webhook> _webhooks = [];
  TelegramConfig? _telegramConfig;
  bool _loading = true;
  late TextEditingController _botTokenController;
  late TextEditingController _chatIdController;
  bool _notificationsEnabled = false;

  @override
  void initState() {
    super.initState();
    _botTokenController = TextEditingController();
    _chatIdController = TextEditingController();
    if (widget.currentUser != null) {
      _loadSettings();
    } else {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _botTokenController.dispose();
    _chatIdController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    setState(() => _loading = true);
    final db = DatabaseService.instance;
    final webhooks = await db.getWebhooks(userId: widget.currentUser!.id);
    final tg = await db.getTelegramConfig(userId: widget.currentUser!.id);
    if (mounted) {
      setState(() {
        _webhooks = webhooks;
        _telegramConfig = tg;
        _botTokenController.text = tg?.botToken ?? '';
        _chatIdController.text = tg?.chatId ?? '';
        _notificationsEnabled = tg?.notificationsActivees ?? false;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Paramètres')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.settings, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('Connectez-vous pour accéder aux paramètres', style: TextStyle(color: Colors.grey, fontSize: 16)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: widget.onLogin,
                child: const Text('Se connecter'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF2196F3)))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSectionHeader('Intégrations'),
                const SizedBox(height: 12),
                _buildTelegramCard(),
                const SizedBox(height: 16),
                _buildWebhooksSection(),
                const SizedBox(height: 24),
                _buildSectionHeader('Scan & Surveillance'),
                const SizedBox(height: 12),
                _buildScanSettings(),
                const SizedBox(height: 24),
                _buildSectionHeader('À propos'),
                const SizedBox(height: 12),
                _buildAboutCard(),
              ],
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
    );
  }

  Widget _buildTelegramCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF0088CC).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.telegram, color: Color(0xFF0088CC), size: 24),
        ),
        title: const Text('Telegram', style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          _telegramConfig != null && _telegramConfig!.notificationsActivees
              ? 'Notifications activées'
              : 'Non configuré',
          style: TextStyle(color: _telegramConfig != null ? const Color(0xFF27AE60) : Colors.grey, fontSize: 13),
        ),
        initiallyExpanded: _telegramConfig != null,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _botTokenController,
                  decoration: const InputDecoration(
                    labelText: 'Bot Token',
                    hintText: 'Ex: 123456:ABC-DEF123',
                    prefixIcon: Icon(Icons.vpn_key, color: Color(0xFF0088CC)),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _chatIdController,
                  decoration: const InputDecoration(
                    labelText: 'Chat ID',
                    hintText: 'Ex: -100123456789',
                    prefixIcon: Icon(Icons.chat, color: Color(0xFF0088CC)),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('Activer les notifications'),
                    const Spacer(),
                    Switch(
                      value: _notificationsEnabled,
                      activeColor: const Color(0xFF0088CC),
                      onChanged: (v) => setState(() => _notificationsEnabled = v),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _saveTelegram,
                  icon: const Icon(Icons.save, size: 18),
                  label: const Text('Enregistrer Telegram'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0088CC),
                    foregroundColor: Colors.white,
                  ),
                ),
                if (_telegramConfig != null) ...[
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: _testTelegram,
                    icon: const Icon(Icons.send, size: 18),
                    label: const Text('Tester la connexion'),
                    style: TextButton.styleFrom(foregroundColor: const Color(0xFF0088CC)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveTelegram() async {
    final token = _botTokenController.text.trim();
    final chatId = _chatIdController.text.trim();
    if (token.isEmpty || chatId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez remplir le Bot Token et le Chat ID'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    final config = TelegramConfig(
      botToken: token,
      chatId: chatId,
      notificationsActivees: _notificationsEnabled,
      utilisateurId: widget.currentUser!.id,
    );
    await DatabaseService.instance.saveTelegramConfig(config);
    await _loadSettings();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Configuration Telegram sauvegardée'),
          backgroundColor: Color(0xFF27AE60),
        ),
      );
    }
  }

  Future<void> _testTelegram() async {
    final token = _botTokenController.text.trim();
    final chatId = _chatIdController.text.trim();
    if (token.isEmpty || chatId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Configurez d\'abord le Bot Token et le Chat ID'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    try {
      final uri = Uri.parse('https://api.telegram.org/bot$token/sendMessage');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'chat_id': chatId,
          'text': 'Test de connexion depuis Ouedkniss Notifier Pro ✅',
        }),
      );
      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Connexion Telegram réussie !'),
              backgroundColor: Color(0xFF27AE60),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur Telegram: ${response.body}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur de connexion: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildWebhooksSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF9C27B0).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.webhook, color: Color(0xFF9C27B0), size: 24),
            ),
            title: const Text('Webhooks', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${_webhooks.length} webhook(s) configuré(s)', style: const TextStyle(fontSize: 13)),
            trailing: IconButton(
              icon: const Icon(Icons.add_circle, color: Color(0xFF2196F3)),
              onPressed: _showAddWebhookDialog,
            ),
          ),
          if (_webhooks.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text('Aucun webhook configuré. Les webhooks permettent d\'envoyer des notifications vers vos services.',
                  style: TextStyle(color: Colors.grey, fontSize: 13)),
            )
          else
            ..._webhooks.map((w) => _buildWebhookTile(w)),
        ],
      ),
    );
  }

  Widget _buildWebhookTile(Webhook webhook) {
    return ListTile(
      title: Text(webhook.nom),
      subtitle: Text(webhook.url, style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Switch(
            value: webhook.actif,
            activeColor: const Color(0xFF2196F3),
            onChanged: (v) {},
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
            onPressed: () => _deleteWebhook(webhook.id!),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddWebhookDialog() async {
    final nameController = TextEditingController();
    final urlController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nouveau Webhook'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nom', hintText: 'Ex: Discord Alertes'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: urlController,
              decoration: const InputDecoration(labelText: 'URL', hintText: 'https://...'),
              keyboardType: TextInputType.url,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );

    if (result == true && nameController.text.isNotEmpty && urlController.text.isNotEmpty) {
      final webhook = Webhook(
        nom: nameController.text.trim(),
        url: urlController.text.trim(),
        utilisateurId: widget.currentUser!.id,
      );
      await DatabaseService.instance.createWebhook(webhook);
      _loadSettings();
    }
  }

  Future<void> _deleteWebhook(int id) async {
    await DatabaseService.instance.deleteWebhook(id);
    _loadSettings();
  }

  Widget _buildScanSettings() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: const Column(
        children: [
          ListTile(
            leading: Icon(Icons.timer, color: Color(0xFF2196F3)),
            title: Text('Intervalle de scan'),
            subtitle: Text('Toutes les 30 minutes'),
            trailing: Icon(Icons.chevron_right, color: Colors.grey),
          ),
          Divider(height: 1, indent: 72),
          ListTile(
            leading: Icon(Icons.image_search, color: Color(0xFF27AE60)),
            title: Text('Reconnaissance d\'images'),
            subtitle: Text('Disponible dans la version Pro'),
            trailing: Icon(Icons.lock_outline, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: const Column(
        children: [
          ListTile(
            leading: Icon(Icons.info_outline, color: Color(0xFF2196F3)),
            title: Text('Version'),
            subtitle: Text('1.0.0'),
          ),
          Divider(height: 1, indent: 72),
          ListTile(
            leading: Icon(Icons.description, color: Color(0xFF2196F3)),
            title: Text('Ouedkniss Notifier Pro'),
            subtitle: Text('Système d\'alerte intelligent pour Ouedkniss'),
          ),
        ],
      ),
    );
  }
}
