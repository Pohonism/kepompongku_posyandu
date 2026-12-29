import 'enums.dart';

/// Entity pengguna aplikasi (`Orang Tua` atau `Kader/Bidan`).
///
/// Seluruh key JSON memakai `snake_case` agar siap dipetakan langsung ke tabel database.
class AppUser {
  const AppUser({
    required this.id,
    required this.role,
    required this.fullName,
    required this.phone,
    this.cadreCode,
    this.nik,
    this.avatarUrl,
    this.posyanduId,
    this.isSipVerified = false,
  });

  final String id;
  final UserRole role;
  final String fullName;
  final String phone;
  final String? cadreCode;
  final String? nik;
  final String? avatarUrl;
  final String? posyanduId;
  final bool isSipVerified;

  /// Menghasilkan inisial 2 huruf untuk `AvatarCircle` (contoh: `"Bidan Siti Aminah"` -> `"SA"`).
  String get initials {
    final cleaned = fullName
        .replaceAll(
          RegExp(r'^(Bidan|Ibu|Bapak|Kader|dr\.)\s+', caseSensitive: false),
          '',
        )
        .trim();
    final parts = cleaned
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'KP';
    if (parts.length == 1) {
      final word = parts.first;
      return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  /// Nama panggilan singkat untuk sapaan Beranda (contoh: `"Ibu Nurul Aini"` -> `"Ibu Nurul"`).
  String get shortGreetingName {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length <= 2) return fullName.trim();
    return '${parts[0]} ${parts[1]}';
  }

  AppUser copyWith({
    String? id,
    UserRole? role,
    String? fullName,
    String? phone,
    String? cadreCode,
    String? nik,
    String? avatarUrl,
    String? posyanduId,
    bool? isSipVerified,
  }) {
    return AppUser(
      id: id ?? this.id,
      role: role ?? this.role,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      cadreCode: cadreCode ?? this.cadreCode,
      nik: nik ?? this.nik,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      posyanduId: posyanduId ?? this.posyanduId,
      isSipVerified: isSipVerified ?? this.isSipVerified,
    );
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      role: UserRole.fromJson(json['role'] as String),
      fullName: json['full_name'] as String,
      phone: json['phone'] as String,
      cadreCode: json['cadre_code'] as String?,
      nik: json['nik'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      posyanduId: json['posyandu_id'] as String?,
      isSipVerified: (json['is_sip_verified'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'role': role.jsonValue,
      'full_name': fullName,
      'phone': phone,
      'cadre_code': cadreCode,
      'nik': nik,
      'avatar_url': avatarUrl,
      'posyandu_id': posyanduId,
      'is_sip_verified': isSipVerified,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppUser &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          role == other.role &&
          fullName == other.fullName &&
          phone == other.phone &&
          cadreCode == other.cadreCode &&
          nik == other.nik &&
          avatarUrl == other.avatarUrl &&
          posyanduId == other.posyanduId &&
          isSipVerified == other.isSipVerified;

  @override
  int get hashCode => Object.hash(
    id,
    role,
    fullName,
    phone,
    cadreCode,
    nik,
    avatarUrl,
    posyanduId,
    isSipVerified,
  );
}
