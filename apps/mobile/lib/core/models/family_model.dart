import 'package:json_annotation/json_annotation.dart';
import 'user_model.dart';

part 'family_model.g.dart';

@JsonSerializable()
class FamilyModel {
  final String id;
  final String name;
  @JsonKey(name: 'owner_id')
  final String ownerId;
  final UserModel? owner;
  final List<FamilyMemberModel>? members;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  FamilyModel({
    required this.id,
    required this.name,
    required this.ownerId,
    this.owner,
    this.members,
    required this.createdAt,
  });

  factory FamilyModel.fromJson(Map<String, dynamic> json) =>
      _$FamilyModelFromJson(json);

  Map<String, dynamic> toJson() => _$FamilyModelToJson(this);
}

@JsonSerializable()
class FamilyMemberModel {
  final String id;
  @JsonKey(name: 'family_id')
  final String familyId;
  @JsonKey(name: 'user_id')
  final String userId;
  final String role;
  final UserModel? user;

  FamilyMemberModel({
    required this.id,
    required this.familyId,
    required this.userId,
    required this.role,
    this.user,
  });

  factory FamilyMemberModel.fromJson(Map<String, dynamic> json) =>
      _$FamilyMemberModelFromJson(json);

  Map<String, dynamic> toJson() => _$FamilyMemberModelToJson(this);
}