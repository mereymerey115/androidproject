class FloraUser {
  final String id;
  final String name;
  final String email;

  const FloraUser(
      this.id,
      this.name,
      this.email,
      );

  factory FloraUser.fromJson(Map<String, dynamic> j) {
    return FloraUser(
      j['id'],
      j['name'],
      j['email'],
    );
  }
}