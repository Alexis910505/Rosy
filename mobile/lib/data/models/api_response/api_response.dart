// Modelo simple para respuestas de API con datos genéricos
// No usa Freezed porque los tipos genéricos requieren configuración especial
class ApiResponse<T> {
  final T data;
  final Map<String, dynamic>? meta;

  const ApiResponse({
    required this.data,
    this.meta,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object?) fromJsonT,
  ) {
    return ApiResponse<T>(
      data: fromJsonT(json['data']),
      meta: json['meta'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson(Object? Function(T) toJsonT) {
    return {
      'data': toJsonT(data),
      if (meta != null) 'meta': meta,
    };
  }
}

