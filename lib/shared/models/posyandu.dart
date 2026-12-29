/// Entity unit layanan Posyandu (`Posyandu`).
class Posyandu {
  const Posyandu({
    required this.id,
    required this.name,
    required this.address,
    required this.rw,
    required this.kelurahan,
    this.assignedMidwifeName = 'Bidan Siti Fatimah, Amd.Keb',
  });

  final String id;
  final String name;
  final String address;
  final String rw;
  final String kelurahan;
  final String assignedMidwifeName;

  /// Label ringkas untuk kartu Pangkalan Aktif: `"Posyandu Balita Melati 03 • RW 05"`.
  String get activeBaseLabel => '$name • $rw';

  /// Label singkat untuk top bar kader: `"Posyandu Melati 03"`.
  String get shortTopBarName => name.replaceFirst('Balita ', '');

  /// Label posko di layar Akun Kader: `"Posyandu Balita Melati 03 (RW 05, Mekarwangi)"`.
  String get fullPoskoLabel => '$name ($rw, $kelurahan)';

  Posyandu copyWith({
    String? id,
    String? name,
    String? address,
    String? rw,
    String? kelurahan,
    String? assignedMidwifeName,
  }) {
    return Posyandu(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      rw: rw ?? this.rw,
      kelurahan: kelurahan ?? this.kelurahan,
      assignedMidwifeName: assignedMidwifeName ?? this.assignedMidwifeName,
    );
  }

  factory Posyandu.fromJson(Map<String, dynamic> json) {
    return Posyandu(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String,
      rw: json['rw'] as String,
      kelurahan: json['kelurahan'] as String,
      assignedMidwifeName:
          (json['assigned_midwife_name'] as String?) ??
          'Bidan Siti Fatimah, Amd.Keb',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'rw': rw,
      'kelurahan': kelurahan,
      'assigned_midwife_name': assignedMidwifeName,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Posyandu &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          address == other.address &&
          rw == other.rw &&
          kelurahan == other.kelurahan &&
          assignedMidwifeName == other.assignedMidwifeName;

  @override
  int get hashCode =>
      Object.hash(id, name, address, rw, kelurahan, assignedMidwifeName);
}
