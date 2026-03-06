class AppUser {
  final String id;
  final String name;
  final String email;
  final String role;
  bool isActive;
  List<String> permissions;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.isActive = true,
    List<String>? permissions,
  }) : permissions = permissions ?? [];
}