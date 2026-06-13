import 'package:json_annotation/json_annotation.dart';

part 'sos_alert_model.g.dart';

@JsonSerializable()
class SOSAlertModel {
  final String id;
  @JsonKey(name: 'user_id')
  final String userId;
  final double latitude;
  final double longitude;
  final int battery;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  SOSAlertModel({
    required this.id,
    required this.userId,
    required this.latitude,
    required this.longitude,
    required this.battery,
    required this.createdAt,
  });

  factory SOSAlertModel.fromJson(Map<String, dynamic> json) =>
      _$SOSAlertModelFromJson(json);

  Map<String, dynamic> toJson() => _$SOSAlertModelToJson(this);
}