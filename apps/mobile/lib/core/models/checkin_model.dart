import 'package:json_annotation/json_annotation.dart';

part 'checkin_model.g.dart';

@JsonSerializable()
class CheckinModel {
  final String id;
  @JsonKey(name: 'user_id')
  final String userId;
  final String status; // good, normal, help
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  CheckinModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.createdAt,
  });

  factory CheckinModel.fromJson(Map<String, dynamic> json) =>
      _$CheckinModelFromJson(json);

  Map<String, dynamic> toJson() => _$CheckinModelToJson(this);
}