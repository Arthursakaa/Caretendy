import 'package:material_ui/material_ui.dart';

/// Approved MVP system asset categories (`add_asset.png` & `API_SPECIFICATION.md` §4).
enum AssetCategory {
  electronics(
    id: 'cat-electronics',
    label: 'Electronics',
    icon: Icons.laptop_mac_outlined,
  ),
  vehicle(
    id: 'cat-vehicle',
    label: 'Vehicle',
    icon: Icons.directions_bike_outlined,
  ),
  appliances(
    id: 'cat-appliances',
    label: 'Appliances',
    icon: Icons.kitchen_outlined,
  ),
  furniture(
    id: 'cat-furniture',
    label: 'Furniture',
    icon: Icons.chair_outlined,
  ),
  tools(id: 'cat-tools', label: 'Tools', icon: Icons.build_outlined),
  other(id: 'cat-other', label: 'Other', icon: Icons.category_outlined);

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
