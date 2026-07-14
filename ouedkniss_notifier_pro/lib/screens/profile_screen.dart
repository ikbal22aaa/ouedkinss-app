import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user.dart';
import '../models/alert.dart';
import '../services/database_service.dart';
import 'create_alert_screen.dart';
import 'listings_screen.dart';

class ProfileScreen extends StatefulWidget {
  final User currentUser;

  const ProfileScreen({super.key, required this.currentUser});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Alert> _userAlerts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    final alerts = await DatabaseService.instance.getAlerts(
      userId: widget.currentUser.id,
    );
    if (mounted) {
      setState(() {
        _userAlerts = alerts;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd MMMM yyyy', 'fr_FR');

    return Scaffold(
      appBar: AppBar(title: const Text('Mon Profil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildProfileHeader(),
            const SizedBox(height: 20),
            _buildInfoCard(df),
            const SizedBox(height: 20),
            _buildMyAlertsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: Text(
              widget.currentUser.nomComplet.isNotEmpty
                  ? widget.currentUser.nomComplet[0].toUpperCase()
                  : '?',
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            widget.currentUser.nomComplet,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            widget.currentUser.email,
            style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.9)),
          ),
          if (widget.currentUser.telephone != null) ...[
            const SizedBox(height: 2),
            Text(
              widget.currentUser.telephone!,
              style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.9)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoCard(DateFormat df) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          _infoRow(Icons.person, 'Sexe', widget.currentUser.sexe == 'homme' ? 'Homme' : 'Femme'),
          const Divider(height: 20),
          _infoRow(Icons.calendar_today, 'Membre depuis', df.format(DateTime.parse(widget.currentUser.dateInscription))),
          const Divider(height: 20),
          _infoRow(Icons.badge, 'Rôle', widget.currentUser.role == 'admin' ? 'Administrateur' : 'Utilisateur'),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF2196F3)),
        const SizedBox(width: 12),
        Text('$label: ', style: const TextStyle(color: Colors.grey, fontSize: 14)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      ],
    );
  }

  Widget _buildMyAlertsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Mes Alertes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
            TextButton.icon(
              onPressed: () async {
                await Navigator.push(context, MaterialPageRoute(
                  builder: (_) => CreateAlertScreen(currentUser: widget.currentUser),
                ));
                _loadProfile();
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Nouvelle'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_loading)
          const Center(child: CircularProgressIndicator(color: Color(0xFF2196F3)))
        else if (_userAlerts.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Vous n\'avez pas encore créé d\'alerte.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          )
        else
          ...(_userAlerts.map((alert) => _alertCard(alert))),
      ],
    );
  }

  Widget _alertCard(Alert alert) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(
          color: alert.actif ? const Color(0xFF2196F3) : Colors.grey,
          width: 4,
        )),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: ListTile(
        title: Text(alert.titre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text('${alert.motCle} · ${alert.categorie ?? "Toutes"}',
            style: const TextStyle(fontSize: 12)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.search, size: 20, color: Color(0xFF2196F3)),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(
                  builder: (_) => ListingsScreen(alert: alert),
                ));
              },
            ),
            IconButton(
              icon: const Icon(Icons.edit, size: 20, color: Colors.grey),
              onPressed: () async {
                await Navigator.push(context, MaterialPageRoute(
                  builder: (_) => CreateAlertScreen(currentUser: widget.currentUser, alert: alert),
                ));
                _loadProfile();
              },
            ),
          ],
        ),
      ),
    );
  }
}
