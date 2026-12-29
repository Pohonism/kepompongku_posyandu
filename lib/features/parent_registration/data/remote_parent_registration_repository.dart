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
  const RemoteParentRegistrationRepository({required SupabaseClient client})
    : _client = client;

  final SupabaseClient _client;

  Future<String?> _resolvePosyanduUuid(String posyanduId) async {
    if (SupabaseMappers.isUuid(posyanduId)) return posyanduId;
    final uid = _client.auth.currentUser?.id;
    if (uid != null) {
      final profile = await _client
          .from('profiles')
          .select('active_posyandu_id')
          .eq('id', uid)
          .maybeSingle();
      final activeId = profile?['active_posyandu_id'] as String?;
      if (activeId != null) return activeId;
    }
    final first = await _client
        .from('posyandu_units')
        .select('id')
        .eq('is_active', true)
        .limit(1)
        .maybeSingle();
    return first?['id'] as String?;
  }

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
    List<NewChildDraft> additionalChildren = const [],
  }) async {
    try {
      final normWa = SupabaseMappers.normalizePhone(whatsappNumber);

      final existingParent = await _client
          .from('profiles')
          .select('id, nama_lengkap')
          .eq('no_whatsapp', normWa)
          .maybeSingle();
      if (existingParent != null) {
        throw ValidationException(
          'Nomor WhatsApp $normWa sudah terdaftar atas nama '
          '${existingParent['nama_lengkap']}. Silakan buka menu '
          '"Kelola Orang Tua & Data Anak" untuk menambahkan anak ke akun tersebut.',
        );
      }

      final resolvedPosyanduId = await _resolvePosyanduUuid(posyanduId);
      final cleanNik1 = (childNik != null && childNik.trim().isNotEmpty)
          ? childNik.trim()
          : null;

      String parentId = '';
      String firstChildId = '';

      // Jalur utama: gunakan RPC PostgreSQL `rpc_register_account` (100% berjalan lewat SQL Editor
      // tanpa wajib deploy Edge Function CLI). Bila RPC belum terpasang, fallback ke Edge Function.
      try {
        final rpcRes = await _client.rpc(
          'rpc_register_account',
          params: {
            'p_role': 'orang_tua',
            'p_nama_lengkap': parentFullName.trim(),
            'p_no_whatsapp': normWa,
            'p_password': temporaryPassword,
            'p_posyandu_id': resolvedPosyanduId,
            'p_nama_anak': childFullName.trim(),
            'p_tanggal_lahir_anak': DateFormat('yyyy-MM-dd').format(birthDate),
            'p_jenis_kelamin_anak': SupabaseMappers.toDbGender(gender),
            'p_nik_anak': cleanNik1,
          },
        );
        final map = rpcRes is Map<String, dynamic>
            ? rpcRes
            : <String, dynamic>{};
        parentId = (map['user_id'] as String?) ?? '';
        firstChildId = (map['child_id'] as String?) ?? '';
      } on PostgrestException catch (e) {
        if (e.code == 'PGRST202') {
          // Fallback ke Edge Function `create-parent-account` bila RPC belum dijalankan
          final response = await _client.functions.invoke(
            'create-parent-account',
            body: {
              'parentName': parentFullName.trim(),
              'whatsappNumber': normWa,
              'tempPassword': temporaryPassword,
              if (resolvedPosyanduId != null) 'posyanduId': resolvedPosyanduId,
              'child': {
                'childName': childFullName.trim(),
                'birthDate': DateFormat('yyyy-MM-dd').format(birthDate),
                'gender': SupabaseMappers.toDbGender(gender),
                'childNik': cleanNik1,
              },
            },
          );
          final data = response.data is Map<String, dynamic>
              ? response.data as Map<String, dynamic>
              : <String, dynamic>{};
          if (response.status >= 400 || data['error'] != null) {
            throw ValidationException(
              (data['error'] as String?) ?? 'Gagal membuat akun Orang Tua.',
            );
          }
          final parentJson =
              (data['parent'] as Map<String, dynamic>?) ?? <String, dynamic>{};
          final childJson =
              (data['child'] as Map<String, dynamic>?) ?? <String, dynamic>{};
          parentId = (parentJson['id'] as String?) ?? '';
          firstChildId = (childJson['id'] as String?) ?? '';
        } else {
          throw ValidationException(e.message);
        }
      }

      final parent = AppUser(
        id: parentId,
        role: UserRole.parent,
        fullName: parentFullName.trim(),
        phone: normWa,
        posyanduId: resolvedPosyanduId,
      );

      final firstChild = Child(
        id: firstChildId,
        parentId: parent.id,
        motherName: parent.fullName,
        fullName: childFullName.trim(),
        birthDate: birthDate,
        gender: gender,
        nik: cleanNik1,
      );

      final allCreated = <Child>[firstChild];

      if (additionalChildren.isNotEmpty &&
          resolvedPosyanduId != null &&
          SupabaseMappers.isUuid(parent.id)) {
        for (final extra in additionalChildren) {
          final extraNik = (extra.nik != null && extra.nik!.trim().isNotEmpty)
              ? extra.nik!.trim()
              : null;

          final insertedExtra = await _client
              .from('children')
              .insert({
                'parent_id': parent.id,
                'posyandu_id': resolvedPosyanduId,
                'nama_lengkap': extra.fullName.trim(),
                'status_anak': 'balita',
                'jenis_kelamin': SupabaseMappers.toDbGender(extra.gender),
                'tanggal_lahir': DateFormat(
                  'yyyy-MM-dd',
                ).format(extra.birthDate),
                'nik': extraNik,
                'created_by': _client.auth.currentUser?.id,
              })
              .select('id, nama_lengkap')
              .single();

          allCreated.add(
            Child(
              id: insertedExtra['id'] as String,
              parentId: parent.id,
              motherName: parent.fullName,
              fullName: insertedExtra['nama_lengkap'] as String,
              birthDate: extra.birthDate,
              gender: extra.gender,
              nik: extraNik,
            ),
          );
        }
      }

      return ParentRegistrationResult(
        parent: parent,
        child: firstChild,
        allChildren: allCreated,
      );
    } on AppException {
      rethrow;
    } on PostgrestException catch (e) {
      throw ValidationException('Gagal menyimpan data pendaftaran: ${e.message}');
    } on FunctionException catch (e) {
      final details = e.details;
      final msg = (details is Map && details['error'] is String)
          ? details['error'] as String
          : 'Gagal membuat akun Orang Tua (${e.status}). Pastikan patch SQL sudah dijalankan.';
      throw DataSyncException(msg, code: 'edge_function_error');
    }
  }
}
