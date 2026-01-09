import 'dart:convert';

// Helper function to convert JSON string to a UserModel object
UserModel userModelFromJson(String str) => UserModel.fromJson(json.decode(str));

// Helper function to convert a UserModel object to a JSON string
String userModelToJson(UserModel data) => json.encode(data.toJson());

class UserModel {
  final String userId;
  final String name;
  final String email;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.userId,
    required this.name,
    required this.email,
    required this.createdAt,
    required this.updatedAt,
  });

  // Factory constructor to create a UserModel from a JSON map
  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        userId: json["user_id"],
        name: json["name"],
        email: json["email"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
      );

  // Method to convert a UserModel instance to a JSON map
  Map<String, dynamic> toJson() => {
        "user_id": userId,
        "name": name,
        "email": email,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
      };
}
