import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/listing.dart';
import '../services/database_service.dart';
import 'create_alert_screen.dart';

class HomeScreen extends StatefulWidget {
  final User? currentUser;
  final VoidCallback onLogin;

  const HomeScreen({super.key, this.currentUser, required this.onLogin});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _alertCount = 0;
  int _unreadCount = 0;
  List<Listing> _recentListings = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final db = DatabaseService.instance;
    final alerts = await db.getAlertCount(userId: widget.currentUser?.id);
    final unread = await db.getUnreadListingCount();
    final recent = await db.getListings(seulementNonVus: true);

    if (mounted) {
      setState(() {
        _alertCount = alerts;
        _unreadCount = unread;
        _recentListings = recent.take(5).toList();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ouedkniss Notifier', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          if (widget.currentUser == null)
            TextButton.icon(
              onPressed: widget.onLogin,
              icon: const Icon(Icons.login, color: Colors.white, size: 20),
              label: const Text('Connexion', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF2196F3)))
          : RefreshIndicator(
              onRefresh: _loadData,
              color: const Color(0xFF2196F3),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    _buildHero(),
                    _buildStats(),
                    _buildFeatures(),
                    _buildRecentListings(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHero() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2196F3), Color(0xFF1976D2), Color(0xFF1565C0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.notifications_active, size: 48, color: Colors.white),
          ),
          const SizedBox(height: 20),
          const Text(
            'Ne ratez plus aucune\nbonne affaire sur Ouedkniss',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Créez des alertes personnalisées et recevez des notifications instantanées.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.9), height: 1.5),
          ),
          const SizedBox(height: 24),
          if (widget.currentUser != null)
            ElevatedButton.icon(
              onPressed: () async {
                await Navigator.push(context, MaterialPageRoute(
                  builder: (_) => CreateAlertScreen(currentUser: widget.currentUser!),
                ));
                _loadData();
              },
              icon: const Icon(Icons.add_alert, size: 18),
              label: const Text('Créer une alerte'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF2196F3),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
              ),
            )
          else
            ElevatedButton.icon(
              onPressed: widget.onLogin,
              icon: const Icon(Icons.login, size: 18),
              label: const Text('Se connecter'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF2196F3),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStats() {
    return Transform.translate(
      offset: const Offset(0, -20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(child: _statCard('$_alertCount', 'Alertes\nactives', Icons.notifications, const Color(0xFF2196F3))),
            const SizedBox(width: 12),
            Expanded(child: _statCard('$_unreadCount', 'Nouvelles\nannonces', Icons.fiber_new, const Color(0xFFE67E22))),
            const SizedBox(width: 12),
            Expanded(child: _statCard('24/7', 'Surveillance', Icons.timeline, const Color(0xFF27AE60))),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Colors.grey, height: 1.3)),
        ],
      ),
    );
  }

  Widget _buildFeatures() {
    final features = [
      {'icon': Icons.search, 'title': 'Recherche intelligente', 'desc': 'Mots-clés, prix, wilaya, catégorie.', 'color': const Color(0xFF2196F3)},
      {'icon': Icons.telegram, 'title': 'Telegram intégré', 'desc': 'Recevez des alertes sur Telegram.', 'color': const Color(0xFF0088CC)},
      {'icon': Icons.webhook, 'title': 'Webhooks personnalisés', 'desc': 'Intégrez vos propres services.', 'color': const Color(0xFF9C27B0)},
      {'icon': Icons.image_search, 'title': 'Reconnaissance image', 'desc': 'Identifiez les catégories par photo.', 'color': const Color(0xFF27AE60)},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const Text(
            'Fonctionnalités',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
          ),
          const SizedBox(height: 4),
          const Text('Surveillez Ouedkniss comme jamais', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.1,
            ),
            itemCount: features.length,
            itemBuilder: (context, index) {
              final f = features[index];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 3)),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (f['color'] as Color).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(f['icon'] as IconData, color: f['color'] as Color, size: 28),
                    ),
                    const SizedBox(height: 10),
                    Text(f['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), textAlign: TextAlign.center),
                    const SizedBox(height: 4),
                    Text(f['desc'] as String, style: const TextStyle(fontSize: 11, color: Colors.grey), textAlign: TextAlign.center),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRecentListings() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const Text(
            'Nouvelles annonces',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
          ),
          const SizedBox(height: 12),
          if (_recentListings.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Aucune nouvelle annonce pour le moment.\nCréez une alerte pour commencer.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            )
          else
            ...(_recentListings.map((l) => _listingCard(l))),
        ],
      ),
    );
  }

  Widget _listingCard(Listing listing) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: const Color(0xFF2196F3), width: 4)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFF2196F3).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: listing.imageUrl != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(listing.imageUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholderIcon()),
                    )
                  : _placeholderIcon(),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    listing.titre,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${listing.prix.toStringAsFixed(0)} DA',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF2196F3)),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(listing.wilaya ?? 'Algérie', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2196F3).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(listing.categorie, style: const TextStyle(fontSize: 10, color: Color(0xFF2196F3))),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholderIcon() {
    return const Icon(Icons.image, color: Color(0xFF2196F3), size: 30);
  }
}
