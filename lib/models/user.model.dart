import 'dart:convert';

UserModel userModelFromJson(String str) => UserModel.fromJson(json.decode(str));

String userModelToJson(UserModel data) => json.encode(data.toJson());

class UserModel {
  final String name;
  final String email;
  final String phoneNumber;
  final String password;
  final String confirmPassword;
  final String? businessName;
  final String? serviceCategory;
  final String? businessDescription;
  final String userType;

  UserModel({
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.password,
    required this.confirmPassword,
     this.businessName,
    this.serviceCategory,
    this.businessDescription,
    required this.userType,
  });

  UserModel copyWith({
    String? name,
    String? email,
    String? phoneNumber,
    String? password,
    String? confirmPassword,
    String? businessName,
    String? serviceCategory,
    String? businessDescription,
    String? userType,
  }) =>
      UserModel(
        name: name ?? this.name,
        email: email ?? this.email,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        password: password ?? this.password,
        confirmPassword: confirmPassword ?? this.confirmPassword,
        businessName: businessName ?? this.businessName,
        serviceCategory: serviceCategory ?? this.serviceCategory,
        businessDescription: businessDescription ?? this.businessDescription,
        userType: userType ?? this.userType,
      );

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    name: json["name"],
    email: json["email"],
    phoneNumber: json["phoneNumber"],
    password: json["password"],
    confirmPassword: json["confirmPassword"],
    businessName: json["BusinessName"],
    serviceCategory: json["serviceCategory"],
    businessDescription: json["businessDescription"],
    userType: json["userType"],
  );

  Map<String, dynamic> toJson() => {
    "name": name,
    "email": email,
    "phoneNumber": phoneNumber,
    "password": password,
    "confirmPassword": confirmPassword,
    "BusinessName": businessName,
    "serviceCategory": serviceCategory,
    "businessDescription": businessDescription,
    "userType": userType,
  };
}
