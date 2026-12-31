import 'package:flutter/material.dart';

class MaintenanceCategory {
  final String id;
  final String name;
  final IconData icon;
  final Color color;

  const MaintenanceCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  static List<MaintenanceCategory> defaults() => const [
        MaintenanceCategory(
          id: 'plumbing',
          name: 'Plumbing',
          icon: Icons.plumbing_outlined,
          color: Color(0xFF0EA5E9),
        ),
        MaintenanceCategory(
          id: 'electrical',
          name: 'Electrical',
          icon: Icons.electrical_services_outlined,
          color: Color(0xFFF59E0B),
        ),
        MaintenanceCategory(
          id: 'cleaning',
          name: 'Cleaning',
          icon: Icons.cleaning_services_outlined,
          color: Color(0xFF10B981),
        ),
        MaintenanceCategory(
          id: 'gardening',
          name: 'Gardening',
          icon: Icons.park_outlined,
          color: Color(0xFF22C55E),
        ),
        MaintenanceCategory(
          id: 'security',
          name: 'Security',
          icon: Icons.security_outlined,
          color: Color(0xFF6366F1),
        ),
        MaintenanceCategory(
          id: 'general',
          name: 'General Repairs',
          icon: Icons.build_outlined,
          color: Color(0xFF64748B),
        ),
      ];
}
