import 'package:flutter/foundation.dart';

import '../../assets/domain/asset_item.dart';

/// Recorded maintenance log domain model aligned with `API_SPECIFICATION.md` §7.
@immutable
class MaintenanceLog {
  const MaintenanceLog({
    required this.id,
    required this.assetId,
    required this.assetName,
    required this.title,
    required this.performedDate,
    this.scheduleId,
    this.cost,
    this.currencyCode = 'IDR',
    this.providerName,
    this.notes,
    this.illustration = AssetIllustrationType.none,
  });

  final String id;
  final String assetId;
  final String assetName;
  final String title;
  final DateTime performedDate;
  final String? scheduleId;
  final int? cost;
  final String currencyCode;
  final String? providerName;
  final String? notes;
  final AssetIllustrationType illustration;

  bool get isLinkedToSchedule => scheduleId != null;

  MaintenanceLog copyWith({
    String? id,
    String? assetId,
    String? assetName,
    String? title,
    DateTime? performedDate,
    String? scheduleId,
    int? cost,
    String? currencyCode,
    String? providerName,
    String? notes,
    AssetIllustrationType? illustration,
  }) {
    return MaintenanceLog(
      id: id ?? this.id,
      assetId: assetId ?? this.assetId,
      assetName: assetName ?? this.assetName,
      title: title ?? this.title,
      performedDate: performedDate ?? this.performedDate,
      scheduleId: scheduleId ?? this.scheduleId,
      cost: cost ?? this.cost,
      currencyCode: currencyCode ?? this.currencyCode,
      providerName: providerName ?? this.providerName,
      notes: notes ?? this.notes,
      illustration: illustration ?? this.illustration,
    );
  }
}

/// Request payload for creating or updating a manual [MaintenanceLog].
@immutable
class MaintenanceLogInput {
  const MaintenanceLogInput({
    required this.assetId,
    required this.assetName,
    required this.title,
    required this.performedDate,
    this.scheduleId,
    this.cost,
    this.providerName,
    this.notes,
    this.illustration = AssetIllustrationType.none,
  });

  final String assetId;
  final String assetName;
  final String title;
  final DateTime performedDate;
  final String? scheduleId;
  final int? cost;
  final String? providerName;
  final String? notes;
  final AssetIllustrationType illustration;
}
