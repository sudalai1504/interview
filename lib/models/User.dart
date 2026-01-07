import 'dart:io';

class UserModel {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String? imagePath;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.imagePath,
  });

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "email": email,
    "phone": phone,
    "imagePath": imagePath,
  };

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json["id"],
      name: json["name"],
      email: json["email"],
      phone: json["phone"],
      imagePath: json["imagePath"],
    );
  }

  File? get imageFile =>
      imagePath != null ? File(imagePath!) : null;
}
