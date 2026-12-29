import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/supabase/supabase_mappers.dart';
import '../../../../shared/models/app_user.dart';
import '../../../../shared/models/child.dart';
import '../../../../shared/models/enums.dart';
import '../domain/parent_registration_repository.dart';

class RemoteParentRegistrationRepository
    implements ParentRegistrationRepository {
  RemoteParentRegistrationRepository({required SupabaseClient client})
    : _client = client;

  final SupabaseClient _client;

  @override
  Future<ParentRegistrationResult> registerParentAndChild({
    required String parentFullName,
    required String whatsappNumber,
    required String temporaryPassword,
    required String childFullName,
    required DateTime birthDate,
    required Gender gender,
    required String posyanduId,
    String? childNik,
  }) async {
    try {
      final response = await _client.functions.invoke(
        'create-parent-account',
        body: {
          'parentName': parentFullName.trim(),
          'whatsappNumber': SupabaseMappers.normalizePhone(whatsappNumber),
          'tempPassword': temporaryPassword,
          if (SupabaseMappers.isUuid(posyanduId)) 'posyanduId': posyanduId,
          'child': {
            'childName': childFullName.trim(),
            'birthDate': DateFormat('yyyy-MM-dd').format(birthDate),
            'gender': SupabaseMappers.toDbGender(gender),
            'childNik': (childNik != null && childNik.trim().isNotEmpty)
                ? childNik.trim()
                : null,
          },
        },
      );

      final data = response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : <String, dynamic>{};

      if (response.status >= 400 || data['error'] != null) {
        throw ValidationException(
          (data['error'] as String?) ??
              'Gagal membuat akun Orang Tua. Pastikan Edge Function create-parent-account sudah aktif.',
        );
      }

      final parentJson =
          (data['parent'] as Map<String, dynamic>?) ?? <String, dynamic>{};
      final childJson =
          (data['child'] as Map<String, dynamic>?) ?? <String, dynamic>{};

      final parent = AppUser(
        id: (parentJson['id'] as String?) ?? '',
        role: UserRole.parent,
        fullName: (parentJson['nama_lengkap'] as String?) ?? parentFullName,
        phone: (parentJson['no_whatsapp'] as String?) ?? whatsappNumber,
        posyanduId: SupabaseMappers.isUuid(posyanduId) ? posyanduId : null,
      );

      final child = Child(
        id: (childJson['id'] as String?) ?? '',
        parentId: parent.id,
        motherName: parent.fullName,
        fullName: (childJson['nama_lengkap'] as String?) ?? childFullName,
        birthDate: birthDate,
        gender: gender,
        nik: childNik,
      );

      return ParentRegistrationResult(parent: parent, child: child);
    } on AppException {
      rethrow;
    } on FunctionException catch (e) {
      final details = e.details;
      final msg = (details is Map && details['error'] is String)
          ? details['error'] as String
          : 'Gagal memanggil Edge Function create-parent-account (${e.status}).';
      throw DataSyncException(msg, code: 'edge_function_error');
    }
  }
}
