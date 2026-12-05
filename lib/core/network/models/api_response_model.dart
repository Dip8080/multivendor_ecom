import 'pagination_meta_model.dart';

/// Standard success response envelope returned by the Bazaarly API.
class ApiResponseModel<T> {
  const ApiResponseModel({
    required this.success,
    required this.message,
    this.statusCode,
    this.meta,
    this.data,
  });

  final bool success;
  final int? statusCode;
  final String message;
  final PaginationMetaModel? meta;
  final T? data;

  factory ApiResponseModel.fromJson(
    Map<String, dynamic> json,
    T Function(Object? rawData)? fromJsonT,
  ) {
    final rawMeta = json['meta'];
    final rawData = json['data'];
    return ApiResponseModel<T>(
      success: json['success'] as bool? ?? false,
      statusCode: (json['statusCode'] as num?)?.toInt(),
      message: json['message'] as String? ?? '',
      meta: rawMeta is Map<String, dynamic>
          ? PaginationMetaModel.fromJson(rawMeta)
          : null,
      data: fromJsonT != null && rawData != null ? fromJsonT(rawData) : null,
    );
  }
}
