class User {
  final String username;
  final String passwordHash;
  final String rango;

  const User({
    required this.username, 
    required this.passwordHash,
    this.rango = 'usuario',
  });

    static User fromJson(json) => User(
      username: json['username'],
      passwordHash: json['passwordHash'],
      rango: json['rango'],
    );

    // método de JSON a objeto
  factory User.fromJson(Map<String, dynamic> json) => User(
        username: json['username'] as String,
        passwordHash: json['passwordHash'] as String,
        rango: (json['rango'] as String?) ?? 'usuario',
      );

  // metodo de objeto a JSON
  Map<String, dynamic> toJson() => {
        'username': username,
        'passwordHash': passwordHash,
        'rango': rango,
      };
}