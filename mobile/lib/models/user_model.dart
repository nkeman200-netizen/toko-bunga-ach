/// Model pengguna Tunas Mekar Jaya selaras dengan payload JSON API CI4.
class UserModel {
  const UserModel({
    required this.id,
    required this.nama,
    required this.email,
    required this.noHp,
    required this.role,
    required this.isActive,
  });

  final int id;
  final String nama;
  final String email;
  final String? noHp;
  final String role;
  final bool isActive;

  bool get isCustomer => role == 'customer';
  bool get isStaff => role == 'staff';
  bool get isOwner => role == 'owner';
  bool get isAdmin => isStaff || isOwner;

  /// Mengambil maksimal 2 huruf inisial nama untuk avatar profil.
  String get initials {
    final parts = nama
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return 'TM';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawActive = json['is_active'];
    final active = rawActive is bool
        ? rawActive
        : (int.tryParse(rawActive?.toString() ?? '1') ?? 1) == 1;

    return UserModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      nama: (json['nama'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      noHp: json['no_hp']?.toString(),
      role: (json['role'] ?? 'customer').toString(),
      isActive: active,
    );
  }
}
