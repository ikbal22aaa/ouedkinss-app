import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/alert.dart';
import '../models/listing.dart';
import '../services/database_service.dart';
import 'listing_detail_screen.dart';

class ListingsScreen extends StatefulWidget {
  final Alert? alert;
  final String? categorie;

  const ListingsScreen({super.key, this.alert, this.categorie});

  @override
  State<ListingsScreen> createState() => _ListingsScreenState();
}

class _ListingsScreenState extends State<ListingsScreen> {
  List<Listing> _listings = [];
  bool _loading = true;
  String _filterWilaya = 'Toutes';
  bool _nonVusSeulement = false;

  final _wilayas = ['Toutes', 'Alger', 'Oran', 'Constantine', 'Annaba', 'Blida', 'Sétif', 'Tlemcen', 'Béjaïa'];

  @override
  void initState() {
    super.initState();
    _loadListings();
  }

  Future<void> _loadListings() async {
    setState(() => _loading = true);

    final db = DatabaseService.instance;
    final wilaya = _filterWilaya == 'Toutes' ? null : _filterWilaya;
    final listings = await db.getListings(
      alerteId: widget.alert?.id,
      categorie: widget.categorie,
      wilaya: wilaya,
      seulementNonVus: _nonVusSeulement ? true : null,
    );

    if (mounted) {
      setState(() {
        _listings = listings;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.alert?.titre ?? widget.categorie ?? 'Annonces'),
        actions: [
          IconButton(
            icon: Icon(_nonVusSeulement ? Icons.fiber_new : Icons.fiber_new_outlined),
            tooltip: 'Non lues seulement',
            onPressed: () {
              setState(() => _nonVusSeulement = !_nonVusSeulement);
              _loadListings();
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
                    onRefresh: _loadListings,
                    color: const Color(0xFF2196F3),
                    child: _listings.isEmpty
                        ? ListView(
                            children: [
                              SizedBox(
                                height: 300,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.inbox, size: 64, color: Colors.grey),
                                      const SizedBox(height: 16),
                                      const Text('Aucune annonce trouvée', style: TextStyle(color: Colors.grey, fontSize: 16)),
                                      Text('Aucune annonce ne correspond à vos critères pour le moment.',
                                          style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _listings.length,
                            itemBuilder: (context, index) => _buildListingCard(_listings[index]),
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _wilayas.map((w) {
            final selected = _filterWilaya == w;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(w),
                selected: selected,
                onSelected: (v) {
                  setState(() => _filterWilaya = w);
                  _loadListings();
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

  Widget _buildListingCard(Listing listing) {
    final df = DateFormat('dd/MM/yyyy');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: !listing.vu
            ? Border(left: BorderSide(color: const Color(0xFF2196F3), width: 4))
            : null,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () async {
          if (!listing.vu && listing.id != null) {
            await DatabaseService.instance.markListingAsRead(listing.id!);
          }
          await Navigator.push(context, MaterialPageRoute(
            builder: (_) => ListingDetailScreen(listing: listing),
          ));
          _loadListings();
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFF2196F3).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: listing.imageUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(listing.imageUrl!, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _placeholderIcon()),
                      )
                    : _placeholderIcon(),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            listing.titre,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: listing.vu ? Colors.grey.shade600 : Colors.black87,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (!listing.vu)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF2196F3),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${listing.prix.toStringAsFixed(0)} DA',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: Color(0xFF2196F3),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(listing.wilaya ?? 'Algérie', style: const TextStyle(color: Colors.grey, fontSize: 12)),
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
                    if (listing.etat != null) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.check_circle, size: 14, color: Color(0xFF27AE60)),
                          const SizedBox(width: 4),
                          Text(listing.etat!, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          const Spacer(),
                          Text(df.format(DateTime.parse(listing.dateAnnonce)),
                              style: const TextStyle(color: Colors.grey, fontSize: 11)),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholderIcon() {
    return const Icon(Icons.image, color: Color(0xFF2196F3), size: 40);
  }
}
