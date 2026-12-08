class AppUserEntity {
  const AppUserEntity({
    required this.id,
    required this.email,
    required this.fullName,
    this.address = '',
    this.imageUrl = '',
  });

  final String id;
  final String email;
  final String fullName;
  final String address;
  final String imageUrl;
}
