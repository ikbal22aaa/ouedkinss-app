import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/listing.dart';

class ListingDetailScreen extends StatelessWidget {
  final Listing listing;

  const ListingDetailScreen({super.key, required this.listing});

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd MMMM yyyy à HH:mm', 'fr_FR');

    return Scaffold(
      appBar: AppBar(title: const Text('Détail de l\'annonce')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildImage(),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    listing.titre,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${listing.prix.toStringAsFixed(0)} DA',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2196F3),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildInfoRow(Icons.category, 'Catégorie', listing.categorie),
                  if (listing.wilaya != null)
                    _buildInfoRow(Icons.location_on, 'Wilaya', listing.wilaya!),
                  if (listing.commune != null)
                    _buildInfoRow(Icons.location_city, 'Commune', listing.commune!),
                  if (listing.etat != null)
                    _buildInfoRow(Icons.check_circle, 'État', listing.etat!),
                  _buildInfoRow(Icons.calendar_today, 'Date', df.format(DateTime.parse(listing.dateAnnonce))),
                  if (listing.description != null && listing.description!.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text('Description', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
                    const SizedBox(height: 8),
                    Text(
                      listing.description!,
                      style: const TextStyle(fontSize: 14, color: Colors.grey, height: 1.6),
                    ),
                  ],
                  const SizedBox(height: 32),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () => _openUrl(context),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Voir l\'annonce originale'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2196F3),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () => _shareListing(context),
                      icon: const Icon(Icons.share),
                      label: const Text('Partager'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF2196F3),
                        side: const BorderSide(color: Color(0xFF2196F3)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (listing.imageUrl == null) {
      return Container(
        height: 250,
        color: const Color(0xFF2196F3).withOpacity(0.1),
        child: const Center(child: Icon(Icons.image, size: 80, color: Color(0xFF2196F3))),
      );
    }
    return Container(
      height: 250,
      child: Image.network(listing.imageUrl!, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: const Color(0xFF2196F3).withOpacity(0.1),
            child: const Center(child: Icon(Icons.broken_image, size: 80, color: Colors.grey)),
          )),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF2196F3)),
          const SizedBox(width: 10),
          Text('$label: ', style: const TextStyle(color: Colors.grey, fontSize: 14)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF2C3E50))),
        ],
      ),
    );
  }

  Future<void> _openUrl(BuildContext context) async {
    final uri = Uri.parse(listing.sourceUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'ouvrir le lien')),
        );
      }
    }
  }

  void _shareListing(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Lien copié: ${listing.sourceUrl}'),
        backgroundColor: const Color(0xFF27AE60),
      ),
    );
  }
}
