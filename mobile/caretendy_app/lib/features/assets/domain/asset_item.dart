import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/widgets/status_badge.dart';
import 'asset_category.dart';

/// Lightweight preview of an asset's next scheduled care action.
@immutable
class AssetNextScheduleSummary {
  const AssetNextScheduleSummary({
    required this.id,
    required this.title,
    required this.dueDate,
    required this.status,
    required this.recurrenceLabel,
  });

  final String id;
  final String title;
  final DateTime dueDate;
  final CareStatus status;
  final String recurrenceLabel;
}

/// Lightweight preview of a recorded maintenance log on an asset.
@immutable
class AssetMaintenanceLogSummary {
  const AssetMaintenanceLogSummary({
    required this.id,
    required this.title,
    required this.performedDate,
    required this.cost,
    this.providerName,
  });

  final String id;
  final String title;
  final DateTime performedDate;
  final int cost;
  final String? providerName;
}

/// Visual illustration hint mapped to approved Caretendy asset illustrations.
enum AssetIllustrationType { laptop, bicycle, airConditioner, camera, none }

/// Personal asset domain model aligned 1:1 with `API_SPECIFICATION.md` §5.
@immutable
class AssetItem {
  const AssetItem({
    required this.id,
    required this.name,
    required this.category,
    this.brand,
    this.model,
    this.serialNumber,
    this.purchaseDate,
    this.purchasePrice,
    this.warrantyExpiryDate,
    this.locationNote,
    this.notes,
    this.currencyCode = 'IDR',
    this.isArchived = false,
    this.illustration = AssetIllustrationType.none,
    this.nextSchedule,
    this.recentLogs = const [],
    required this.updatedAt,
  });

  final String id;
  final String name;
  final AssetCategory category;
  final String? brand;
  final String? model;
  final String? serialNumber;
  final DateTime? purchaseDate;
  final int? purchasePrice;
  final DateTime? warrantyExpiryDate;
  final String? locationNote;
  final String? notes;
  final String currencyCode;
  final bool isArchived;
  final AssetIllustrationType illustration;
  final AssetNextScheduleSummary? nextSchedule;
  final List<AssetMaintenanceLogSummary> recentLogs;
  final DateTime updatedAt;

  int get totalMaintenanceCost =>
      recentLogs.fold<int>(0, (sum, log) => sum + log.cost);

  CareStatus? get effectiveStatus =>
      isArchived ? CareStatus.inactive : nextSchedule?.status;

  /// Resolves the approved theme-aware illustration path, if available.
  String? illustrationPath(Brightness brightness) {
    return switch (illustration) {
      AssetIllustrationType.laptop => AppAssets.assetLaptop(brightness),
      AssetIllustrationType.bicycle => AppAssets.assetBicycle(brightness),
      AssetIllustrationType.airConditioner => AppAssets.assetAirConditioner(
        brightness,
      ),
      AssetIllustrationType.camera => AppAssets.assetCamera(brightness),
      AssetIllustrationType.none => null,
    };
  }

  AssetItem copyWith({
    String? id,
    String? name,
    AssetCategory? category,
    String? brand,
    String? model,
    String? serialNumber,
    DateTime? purchaseDate,
    int? purchasePrice,
    DateTime? warrantyExpiryDate,
    String? locationNote,
    String? notes,
    String? currencyCode,
    bool? isArchived,
    AssetIllustrationType? illustration,
    AssetNextScheduleSummary? nextSchedule,
    List<AssetMaintenanceLogSummary>? recentLogs,
    DateTime? updatedAt,
  }) {
    return AssetItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      serialNumber: serialNumber ?? this.serialNumber,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      warrantyExpiryDate: warrantyExpiryDate ?? this.warrantyExpiryDate,
      locationNote: locationNote ?? this.locationNote,
      notes: notes ?? this.notes,
      currencyCode: currencyCode ?? this.currencyCode,
      isArchived: isArchived ?? this.isArchived,
      illustration: illustration ?? this.illustration,
      nextSchedule: nextSchedule ?? this.nextSchedule,
      recentLogs: recentLogs ?? this.recentLogs,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Request payload for creating or updating an [AssetItem].
@immutable
class AssetUpsertInput {
  const AssetUpsertInput({
    required this.name,
    required this.category,
    this.brand,
    this.model,
    this.serialNumber,
    this.purchaseDate,
    this.purchasePrice,
    this.warrantyExpiryDate,
    this.locationNote,
    this.notes,
  });

  final String name;
  final AssetCategory category;
  final String? brand;
  final String? model;
  final String? serialNumber;
  final DateTime? purchaseDate;
  final int? purchasePrice;
  final DateTime? warrantyExpiryDate;
  final String? locationNote;
  final String? notes;
}
