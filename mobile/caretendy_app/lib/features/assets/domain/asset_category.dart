import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Approved MVP system asset categories (`add_asset.png` & `API_SPECIFICATION.md` §4).
enum AssetCategory {
  electronics(
    id: 'cat-electronics',
    label: 'Electronics',
    icon: LucideIcons.laptop,
  ),
  vehicle(id: 'cat-vehicle', label: 'Vehicle', icon: LucideIcons.bike),
  appliances(id: 'cat-appliances', label: 'Appliances', icon: LucideIcons.wind),
  furniture(
    id: 'cat-furniture',
    label: 'Furniture',
    icon: LucideIcons.armchair,
  ),
  tools(id: 'cat-tools', label: 'Tools', icon: LucideIcons.wrench),
  other(id: 'cat-other', label: 'Other', icon: LucideIcons.shapes);

  const AssetCategory({
    required this.id,
    required this.label,
    required this.icon,
  });

  final String id;
  final String label;
  final IconData icon;

  static AssetCategory fromId(String id) {
    return AssetCategory.values.firstWhere(
      (c) => c.id == id,
      orElse: () => AssetCategory.other,
    );
  }
}
