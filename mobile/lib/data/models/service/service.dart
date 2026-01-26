// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'service.freezed.dart';
part 'service.g.dart';

@freezed
class Service with _$Service {
  const factory Service({
    required String id,
    required String name,
    String? description,
    required double price,
    @JsonKey(name: 'duration_min') required int durationMin,
    String? category,
    @JsonKey(name: 'image_url') String? imageUrl,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
  }) = _Service;

  factory Service.fromJson(Map<String, dynamic> json) =>
      _$ServiceFromJson(_normalizeJson(json));

  static Map<String, dynamic> _normalizeJson(Map<String, dynamic> json) {
    final normalized = Map<String, dynamic>.from(json);

    // Manejar price que puede venir como String o num
    if (normalized['price'] != null) {
      final priceValue = normalized['price'];
      normalized['price'] = priceValue is String
          ? double.parse(priceValue)
          : (priceValue as num).toDouble();
    }

    // Manejar duration_min que puede venir como String o num
    if (normalized['duration_min'] != null) {
      final durationMinValue = normalized['duration_min'];
      normalized['duration_min'] = durationMinValue is String
          ? int.parse(durationMinValue)
          : (durationMinValue as num).toInt();
    }

    return normalized;
  }
}
