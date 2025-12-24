import 'package:json_annotation/json_annotation.dart';

part 'api_response.g.dart';

@JsonSerializable()
class ApiResponse {
  final String message;
  final String status;
  final String? timestamp;
  final dynamic data;

  ApiResponse({
    required this.message,
    required this.status,
    this.timestamp,
    this.data,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) => _$ApiResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ApiResponseToJson(this);
}
