import 'package:json_annotation/json_annotation.dart';

part 'pet_model.g.dart';

@JsonSerializable()
class PetModel {
  final String id;
  @JsonKey(name: 'owner_id')
  final String ownerId;
  final String name;
  @JsonKey(name: 'photo_url')
  final String? photoUrl;
  final String? breed;
  final String? color;
  final String? notes;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  PetModel({
    required this.id,
    required this.ownerId,
    required this.name,
    this.photoUrl,
    this.breed,
    this.color,
    this.notes,
    required this.createdAt,
  });

  factory PetModel.fromJson(Map<String, dynamic> json) =>
      _$PetModelFromJson(json);

  Map<String, dynamic> toJson() => _$PetModelToJson(this);
}

@JsonSerializable()
class PetAlertModel {
  final String id;
  @JsonKey(name: 'pet_id')
  final String petId;
  final double latitude;
  final double longitude;
  final String? message;
  final bool active;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  final PetModel? pet;

  PetAlertModel({
    required this.id,
    required this.petId,
    required this.latitude,
    required this.longitude,
    this.message,
    required this.active,
    required this.createdAt,
    this.pet,
  });

  factory PetAlertModel.fromJson(Map<String, dynamic> json) =>
      _$PetAlertModelFromJson(json);

  Map<String, dynamic> toJson() => _$PetAlertModelToJson(this);
}

@JsonSerializable()
class PetSightingModel {
  final String id;
  @JsonKey(name: 'pet_id')
  final String petId;
  @JsonKey(name: 'user_id')
  final String userId;
  final double latitude;
  final double longitude;
  @JsonKey(name: 'photo_url')
  final String? photoUrl;
  final String? notes;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  PetSightingModel({
    required this.id,
    required this.petId,
    required this.userId,
    required this.latitude,
    required this.longitude,
    this.photoUrl,
    this.notes,
    required this.createdAt,
  });

  factory PetSightingModel.fromJson(Map<String, dynamic> json) =>
      _$PetSightingModelFromJson(json);

  Map<String, dynamic> toJson() => _$PetSightingModelToJson(this);
}