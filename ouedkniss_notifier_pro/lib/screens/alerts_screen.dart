import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user.dart';
import '../models/alert.dart';
import '../services/database_service.dart';
import 'create_alert_screen.dart';
import 'listings_screen.dart';

class AlertsScreen extends StatefulWidget {
  final User? currentUser;
  final VoidCallback onLogin;

  const AlertsScreen({super.key, this.currentUser, required this.onLogin});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  List<Alert> _alerts = [];
  bool _loading = true;
  String _filterCategorie = 'Toutes';

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    if (widget.currentUser == null) {
      setState(() => _loading = false);
      return;
    }

    setState(() => _loading = true);
    final categorie = _filterCategorie == 'Toutes' ? null : _filterCategorie;
    final alerts = await DatabaseService.instance.getAlerts(
      userId: widget.currentUser!.id,
      categorie: categorie,
    );

    if (mounted) {
      setState(() {
        _alerts = alerts;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mes Alertes')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.notifications_off, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('Connectez-vous pour voir vos alertes', style: TextStyle(color: Colors.grey, fontSize: 16)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: widget.onLogin, child: const Text('Se connecter')),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Alertes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(
                builder: (_) => CreateAlertScreen(currentUser: widget.currentUser!),
              ));
              _loadAlerts();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF2196F3)))
                : RefreshIndicator(
                    onRefresh: _loadAlerts,
                    color: const Color(0xFF2196F3),
                    child: _alerts.isEmpty
                        ? ListView(
                            children: [
                              SizedBox(
                                height: 300,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.notifications_none, size: 64, color: Colors.grey),
                                      const SizedBox(height: 16),
                                      const Text('Aucune alerte configurée', style: TextStyle(color: Colors.grey, fontSize: 16)),
                                      const SizedBox(height: 16),
                                      ElevatedButton.icon(
                                        onPressed: () async {
                                          await Navigator.push(context, MaterialPageRoute(
                                            builder: (_) => CreateAlertScreen(currentUser: widget.currentUser!),
                                          ));
                                          _loadAlerts();
                                        },
                                        icon: const Icon(Icons.add),
                                        label: const Text('Créer une alerte'),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _alerts.length,
                            itemBuilder: (context, index) => _buildAlertCard(_alerts[index]),
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    final categories = ['Toutes', 'Électronique', 'Immobilier', 'Véhicules', 'Jeux vidéo', 'Mode', 'Services'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: categories.map((cat) {
            final selected = _filterCategorie == cat;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(cat),
                selected: selected,
                onSelected: (v) {
                  setState(() => _filterCategorie = cat);
                  _loadAlerts();
                },
                selectedColor: const Color(0xFF2196F3).withOpacity(0.15),
                checkmarkColor: const Color(0xFF2196F3),
                labelStyle: TextStyle(
                  color: selected ? const Color(0xFF2196F3) : Colors.grey.shade700,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildAlertCard(Alert alert) {
    final df = DateFormat('dd/MM/yyyy HH:mm');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () async {
          await Navigator.push(context, MaterialPageRoute(
            builder: (_) => ListingsScreen(alert: alert),
          ));
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: alert.actif
                          ? const Color(0xFF2196F3).withOpacity(0.1)
                          : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.notifications,
                      color: alert.actif ? const Color(0xFF2196F3) : Colors.grey,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(alert.titre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text(alert.motCle, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                      ],
                    ),
                  ),
                  Switch(
                    value: alert.actif,
                    activeColor: const Color(0xFF2196F3),
                    onChanged: (v) async {
                      await DatabaseService.instance.toggleAlert(alert.id!, v);
                      _loadAlerts();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (alert.categorie != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2196F3).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(alert.categorie!, style: const TextStyle(fontSize: 11, color: Color(0xFF2196F3))),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (alert.wilaya != null) ...[
                    const Icon(Icons.location_on, size: 14, color: Colors.grey),
                    const SizedBox(width: 2),
                    Text(alert.wilaya!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(width: 8),
                  ],
                  if (alert.prixMin != null || alert.prixMax != null)
                    Text(
                      '${alert.prixMin?.toStringAsFixed(0) ?? '0'} - ${alert.prixMax?.toStringAsFixed(0) ?? '∞'} DA',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF27AE60), fontWeight: FontWeight.w600),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.access_time, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(df.format(DateTime.parse(alert.dateCreation)), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                    onPressed: () async {
                      await DatabaseService.instance.deleteAlert(alert.id!);
                      _loadAlerts();
                    },
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
