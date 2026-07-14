import 'package:flutter/material.dart';

class CategoryBadge extends StatelessWidget {
  final String category;
  final double size;

  const CategoryBadge({super.key, required this.category, this.size = 40});

  Color _getColor() {
    switch (category.toLowerCase()) {
      case 'électronique':
        return const Color(0xFF2196F3);
      case 'immobilier':
        return const Color(0xFF4CAF50);
      case 'véhicules':
        return const Color(0xFFFF9800);
      case 'jeux vidéo':
        return const Color(0xFF9C27B0);
      case 'mode':
        return const Color(0xFFE91E63);
      case 'services':
        return const Color(0xFF00BCD4);
      case 'emploi':
        return const Color(0xFF607D8B);
      default:
        return const Color(0xFF2196F3);
    }
  }

  IconData _getIcon() {
    switch (category.toLowerCase()) {
      case 'électronique':
        return Icons.phone_android;
      case 'immobilier':
        return Icons.home;
      case 'véhicules':
        return Icons.directions_car;
      case 'jeux vidéo':
        return Icons.sports_esports;
      case 'mode':
        return Icons.checkroom;
      case 'services':
        return Icons.build;
      case 'emploi':
        return Icons.work;
      default:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      alignment: Alignment.center,
      child: Icon(
        _getIcon(),
        color: color,
        size: size * 0.5,
      ),
    );
  }
}
