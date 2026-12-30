class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.avatar,
  });

  /// Throws a [FormatException] when a field is missing or has the wrong type.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    if (json case {
      'id': final int id,
      'email': final String email,
      'first_name': final String firstName,
      'last_name': final String lastName,
      'avatar': final String avatar,
    }) {
      return UserModel(
        id: id,
        email: email,
        firstName: firstName,
        lastName: lastName,
        avatar: avatar,
      );
    }
    throw const FormatException('Invalid user JSON');
  }

  final int id;
  final String email;
  final String firstName;
  final String lastName;
  final String avatar;

  String get fullName => '$firstName $lastName'.trim();

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'first_name': firstName,
    'last_name': lastName,
    'avatar': avatar,
  };
}
