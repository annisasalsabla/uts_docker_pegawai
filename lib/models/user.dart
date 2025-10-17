class User {
  final String id;
  final String fullname;
  final String username;
  final String email;
  final String createdAt;

  User({required this.id, required this.fullname, required this.username, required this.email, required this.createdAt});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      fullname: json['fullname'],
      username: json['username'],
      email: json['email'],
      createdAt: json['created_at'],
    );
  }
}
