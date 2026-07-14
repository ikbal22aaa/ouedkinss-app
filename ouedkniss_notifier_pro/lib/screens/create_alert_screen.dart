import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/alert.dart';
import '../services/database_service.dart';

class CreateAlertScreen extends StatefulWidget {
  final User currentUser;
  final Alert? alert;

  const CreateAlertScreen({super.key, required this.currentUser, this.alert});

  @override
  State<CreateAlertScreen> createState() => _CreateAlertScreenState();
}

class _CreateAlertScreenState extends State<CreateAlertScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titreController = TextEditingController();
  final _motCleController = TextEditingController();
  final _prixMinController = TextEditingController();
  final _prixMaxController = TextEditingController();
  String? _selectedCategorie;
  String? _selectedWilaya;
  String? _selectedEtat;
  bool _loading = false;

  final _categories = ['Électronique', 'Immobilier', 'Véhicules', 'Jeux vidéo', 'Mode', 'Services', 'Emploi', 'Autre'];
  final _wilayas = ['Alger', 'Oran', 'Constantine', 'Annaba', 'Blida', 'Sétif', 'Tlemcen', 'Béjaïa', 'Biskra', 'Batna'];
  final _etats = ['Neuf', 'Comme neuf', 'Très bon état', 'Bon état', 'État moyen', 'Tous'];

  @override
  void initState() {
    super.initState();
    if (widget.alert != null) {
      _titreController.text = widget.alert!.titre;
      _motCleController.text = widget.alert!.motCle;
      _selectedCategorie = widget.alert!.categorie;
      _selectedWilaya = widget.alert!.wilaya;
      _selectedEtat = widget.alert!.etat;
      if (widget.alert!.prixMin != null) {
        _prixMinController.text = widget.alert!.prixMin!.toStringAsFixed(0);
      }
      if (widget.alert!.prixMax != null) {
        _prixMaxController.text = widget.alert!.prixMax!.toStringAsFixed(0);
      }
    }
  }

  @override
  void dispose() {
    _titreController.dispose();
    _motCleController.dispose();
    _prixMinController.dispose();
    _prixMaxController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final alert = Alert(
      id: widget.alert?.id,
      titre: _titreController.text.trim(),
      motCle: _motCleController.text.trim(),
      categorie: _selectedCategorie == 'Toutes' ? null : _selectedCategorie,
      wilaya: _selectedWilaya,
      prixMin: double.tryParse(_prixMinController.text),
      prixMax: double.tryParse(_prixMaxController.text),
      etat: _selectedEtat == 'Tous' ? null : _selectedEtat,
      actif: true,
      utilisateurId: widget.currentUser.id,
    );

    final db = DatabaseService.instance;
    if (widget.alert != null) {
      await db.updateAlert(alert);
    } else {
      await db.createAlert(alert);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.alert != null ? 'Alerte modifiée avec succès' : 'Alerte créée avec succès'),
          backgroundColor: const Color(0xFF27AE60),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.alert != null ? 'Modifier l\'alerte' : 'Nouvelle alerte')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Configurez vos critères de recherche',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
              ),
              const SizedBox(height: 4),
              const Text(
                'Soyez notifié dès qu\'une annonce correspond à vos critères',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _titreController,
                decoration: const InputDecoration(
                  labelText: 'Titre de l\'alerte',
                  hintText: 'Ex: iPhone pas cher',
                  prefixIcon: Icon(Icons.label_outlined, color: Color(0xFF2196F3)),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Veuillez entrer un titre' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _motCleController,
                decoration: const InputDecoration(
                  labelText: 'Mot-clé',
                  hintText: 'Ex: iPhone, appartement, voiture',
                  prefixIcon: Icon(Icons.search, color: Color(0xFF2196F3)),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Veuillez entrer un mot-clé' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategorie,
                decoration: const InputDecoration(
                  labelText: 'Catégorie',
                  prefixIcon: Icon(Icons.category, color: Color(0xFF2196F3)),
                ),
                items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _selectedCategorie = v),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedWilaya,
                decoration: const InputDecoration(
                  labelText: 'Wilaya',
                  prefixIcon: Icon(Icons.location_on, color: Color(0xFF2196F3)),
                ),
                items: _wilayas.map((w) => DropdownMenuItem(value: w, child: Text(w))).toList(),
                onChanged: (v) => setState(() => _selectedWilaya = v),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedEtat,
                decoration: const InputDecoration(
                  labelText: 'État',
                  prefixIcon: Icon(Icons.check_circle_outline, color: Color(0xFF2196F3)),
                ),
                items: _etats.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => setState(() => _selectedEtat = v),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _prixMinController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Prix min (DA)',
                        prefixIcon: Icon(Icons.attach_money, color: Color(0xFF2196F3)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _prixMaxController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Prix max (DA)',
                        prefixIcon: Icon(Icons.attach_money, color: Color(0xFF2196F3)),
                      ),
                      validator: (v) {
                        if (v != null && v.isNotEmpty) {
                          final min = double.tryParse(_prixMinController.text) ?? 0;
                          final max = double.tryParse(v) ?? 0;
                          if (max < min && min > 0) return 'Max < Min';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _loading ? null : _save,
                  child: _loading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                        )
                      : Text(widget.alert != null ? 'Modifier l\'alerte' : 'Créer l\'alerte'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
