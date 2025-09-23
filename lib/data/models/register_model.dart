class Register {
  final String firstName;
  final String lastName;
  final String username;
  final String password;
  final String email;

  Register({
    required this.firstName,
    required this.lastName,
    required this.password,
    required this.username,
    required this.email,
  });

  factory Register.fromJson(Map<String, dynamic> json) => Register(
    username: json['username'] ?? '',
    email: json['email'] ?? '',
    firstName: json['firstName'] ?? '',
    lastName: json['lastName'] ?? '',
    password: json['password'] ?? '',
  );
}
