import 'package:flutter/foundation.dart';

import '../../../core/widgets/status_badge.dart';
import '../data/asset_repository.dart';
import '../domain/asset_category.dart';
import '../domain/asset_item.dart';

/// Centralized state controller for Personal Assets & Dashboard summaries.
class AssetsProvider extends ChangeNotifier {
  AssetsProvider({required this.repository});

  final AssetRepository repository;

  List<AssetItem> _allAssets = const [];
  bool _isLoading = false;
  bool _isSaving = false;
  bool _hasLoaded = false;
  String? _errorMessage;

  String _searchQuery = '';
  AssetCategory? _selectedCategory;
  bool _showArchived = false;

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  AssetCategory? get selectedCategory => _selectedCategory;
  bool get showArchived => _showArchived;

  List<AssetItem> get allAssets => _allAssets;

  List<AssetItem> get activeAssets =>
      _allAssets.where((item) => !item.isArchived).toList(growable: false);

  List<AssetItem> get archivedAssets =>
      _allAssets.where((item) => item.isArchived).toList(growable: false);

  /// Filtered list for the Assets tab.
  List<AssetItem> get filteredAssets {
    final query = _searchQuery.trim().toLowerCase();
    return _allAssets
        .where((item) {
          if (!_showArchived && item.isArchived) return false;
          if (_selectedCategory != null && item.category != _selectedCategory) {
            return false;
          }
          if (query.isNotEmpty) {
            final haystack = [
              item.name,
              item.category.label,
              item.brand ?? '',
              item.model ?? '',
            ].join(' ').toLowerCase();
            if (!haystack.contains(query)) return false;
          }
          return true;
        })
        .toList(growable: false);
  }

  /// Active assets that have a pending schedule sorted by earliest due date.
  List<AssetItem> get upcomingCareAssets {
    final withSchedules = activeAssets
        .where((item) => item.nextSchedule != null)
        .toList();
    withSchedules.sort(
      (a, b) => a.nextSchedule!.dueDate.compareTo(b.nextSchedule!.dueDate),
    );
    return withSchedules;
  }

  int get activeAssetCount => activeAssets.length;

  int get dueSoonOrOverdueCount => activeAssets.where((item) {
    final status = item.nextSchedule?.status;
    return status == CareStatus.overdue ||
        status == CareStatus.dueToday ||
        status == CareStatus.dueSoon;
  }).length;

  List<AssetItem> get recentlyAccessedAssets =>
      activeAssets.take(3).toList(growable: false);

  AssetItem? findById(String id) {
    for (final item in _allAssets) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<void> loadAssets({bool force = false}) async {
    if (_isLoading || (_hasLoaded && !force)) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allAssets = await repository.listAssets(includeArchived: true);
      _hasLoaded = true;
    } catch (_) {
      _errorMessage = 'Unable to load your assets. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) return;
    _searchQuery = value;
    notifyListeners();
  }

  void setSelectedCategory(AssetCategory? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setShowArchived(bool value) {
    if (_showArchived == value) return;
    _showArchived = value;
    notifyListeners();
  }

  Future<AssetItem?> createAsset(AssetUpsertInput input) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await repository.createAsset(input);
      _allAssets = [created, ..._allAssets];
      return created;
    } catch (_) {
      _errorMessage = 'Unable to save asset right now. Please try again.';
      return null;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<AssetItem?> updateAsset(String id, AssetUpsertInput input) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await repository.updateAsset(id, input);
      _allAssets = [
        for (final item in _allAssets) item.id == id ? updated : item,
      ];
      return updated;
    } catch (_) {
      _errorMessage = 'Unable to update asset right now. Please try again.';
      return null;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> setArchived(String id, {required bool archived}) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await repository.setArchived(id, archived: archived);
      _allAssets = [
        for (final item in _allAssets) item.id == id ? updated : item,
      ];
      return true;
    } catch (_) {
      _errorMessage = 'Unable to update asset archive status.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> deleteAsset(String id) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.deleteAsset(id);
      _allAssets = _allAssets
          .where((item) => item.id != id)
          .toList(growable: false);
      return true;
    } catch (_) {
      _errorMessage = 'Unable to delete asset right now.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
