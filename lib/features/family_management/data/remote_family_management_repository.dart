import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/supabase/supabase_mappers.dart';
import '../../../../shared/models/app_user.dart';
import '../../../../shared/models/child.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/queue_entry.dart';
import '../domain/family_management_repository.dart';

class RemoteFamilyManagementRepository implements FamilyManagementRepository {
  const RemoteFamilyManagementRepository({required SupabaseClient client})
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
  Future<List<ParentFamilyAccount>> getParentFamilies({
    required String posyanduId,
  }) async {
    final resolvedPosyanduId = await _resolvePosyanduUuid(posyanduId);
    if (resolvedPosyanduId == null) return const [];

    // 1. Ambil seluruh profil Orang Tua aktif
    final parentRowsRaw = await _client
        .from('profiles')
        .select()
        .eq('role', 'orang_tua')
        .eq('is_active', true)
        .order('nama_lengkap', ascending: true);

    final parentRows = (parentRowsRaw as List<dynamic>)
        .cast<Map<String, dynamic>>();

    // 2. Ambil seluruh balita aktif pada Posyandu ini
    final childrenRowsRaw = await _client
        .from('children')
        .select('*, posyandu:posyandu_units!children_posyandu_id_fkey(nama)')
        .eq('posyandu_id', resolvedPosyanduId)
        .eq('is_active', true)
        .eq('status_anak', 'balita')
        .order('tanggal_lahir', ascending: true);

    final childrenRows = (childrenRowsRaw as List<dynamic>)
        .cast<Map<String, dynamic>>();

    // 3. Ambil pemeriksaan selesai terakhir untuk seluruh anak di Posyandu ini secara batch (hemat query)
    final examRowsRaw = await _client
        .from('examinations')
        .select()
        .eq('posyandu_id', resolvedPosyanduId)
        .eq('status_pemeriksaan', 'selesai')
        .order('tanggal_periksa', ascending: false)
        .order('created_at', ascending: false);

    final examsByChild = <String, List<Map<String, dynamic>>>{};
    for (final ex in (examRowsRaw as List<dynamic>).cast<Map<String, dynamic>>()) {
      final cid = ex['child_id'] as String;
      final bucket = examsByChild.putIfAbsent(cid, () => []);
      if (bucket.length < 2) {
        bucket.add(ex);
      }
    }

    final parentById = <String, AppUser>{};
    for (final pr in parentRows) {
      final appUser = SupabaseMappers.mapProfile(pr);
      parentById[appUser.id] = appUser;
    }

    final childrenByParent = <String, List<Child>>{};
    for (final cr in childrenRows) {
      final pid = cr['parent_id'] as String;
      final parentUser = parentById[pid];
      final posyanduMap = cr['posyandu'] as Map<String, dynamic>?;
      final mappedChild = SupabaseMappers.mapChild(
        row: cr,
        motherName: parentUser?.fullName ?? '',
        posyanduName: (posyanduMap?['nama'] as String?) ?? 'Posyandu Melati',
        latestExams: examsByChild[cr['id'] as String] ?? const [],
      );
      childrenByParent.putIfAbsent(pid, () => []).add(mappedChild);
    }

    // Gabungkan semua Orang Tua yang terdaftar di Posyandu ini ATAU memiliki anak di Posyandu ini
    final result = <ParentFamilyAccount>[];
    for (final p in parentById.values) {
      final kids = childrenByParent[p.id] ?? const <Child>[];
      if (p.posyanduId == resolvedPosyanduId || kids.isNotEmpty) {
        result.add(ParentFamilyAccount(parent: p, children: kids));
      }
    }

    return result;
  }

  @override
  Future<Child> addChildToParent({
    required String parentId,
    required String posyanduId,
    required String fullName,
    required DateTime birthDate,
    required Gender gender,
    String? nik,
    bool enqueueTodaySession = false,
  }) async {
    final resolvedPosyanduId = await _resolvePosyanduUuid(posyanduId);
    if (resolvedPosyanduId == null) {
      throw const ValidationException('Posko Posyandu aktif belum dipilih.');
    }

    final cleanNik = (nik != null && nik.trim().isNotEmpty) ? nik.trim() : null;

    try {
      final inserted = await _client
          .from('children')
          .insert({
            'parent_id': parentId,
            'posyandu_id': resolvedPosyanduId,
            'nama_lengkap': fullName.trim(),
            'status_anak': 'balita',
            'jenis_kelamin': SupabaseMappers.toDbGender(gender),
            'tanggal_lahir': DateFormat('yyyy-MM-dd').format(birthDate),
            'nik': cleanNik,
            'created_by': _client.auth.currentUser?.id,
          })
          .select('*, parent:profiles!children_parent_id_fkey(nama_lengkap)')
          .single();

      final parentMap = inserted['parent'] as Map<String, dynamic>?;
      final createdChild = SupabaseMappers.mapChild(
        row: inserted,
        motherName: (parentMap?['nama_lengkap'] as String?) ?? '',
      );

      if (enqueueTodaySession) {
        try {
          await enqueueChildToTodaySession(
            childId: createdChild.id,
            posyanduId: resolvedPosyanduId,
          );
        } catch (_) {
          // Abaikan bila belum ada sesi terjadwal hari ini
        }
      }

      return createdChild;
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        throw const ValidationException(
          'NIK balita tersebut sudah terdaftar pada profil anak lain.',
        );
      }
      throw DataSyncException('Gagal menambahkan profil anak: ${e.message}');
    }
  }

  @override
  Future<Child> updateChild({
    required String childId,
    required String fullName,
    required DateTime birthDate,
    required Gender gender,
    String? nik,
  }) async {
    final cleanNik = (nik != null && nik.trim().isNotEmpty) ? nik.trim() : null;

    try {
      final updated = await _client
          .from('children')
          .update({
            'nama_lengkap': fullName.trim(),
            'tanggal_lahir': DateFormat('yyyy-MM-dd').format(birthDate),
            'jenis_kelamin': SupabaseMappers.toDbGender(gender),
            'nik': cleanNik,
          })
          .eq('id', childId)
          .select('*, parent:profiles!children_parent_id_fkey(nama_lengkap)')
          .single();

      final parentMap = updated['parent'] as Map<String, dynamic>?;
      return SupabaseMappers.mapChild(
        row: updated,
        motherName: (parentMap?['nama_lengkap'] as String?) ?? '',
      );
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        throw const ValidationException(
          'NIK balita tersebut sudah dipakai oleh profil anak lain.',
        );
      }
      throw DataSyncException('Gagal memperbarui data anak: ${e.message}');
    }
  }

  @override
  Future<void> removeChild({required String childId}) async {
    try {
      // Nonaktifkan profil anak (soft-archive) agar riwayat medis tetap aman & diizinkan RLS Kader
      await _client
          .from('children')
          .update({'is_active': false})
          .eq('id', childId);

      // Batalkan antrean yang masih berstatus 'menunggu' untuk anak tersebut
      await _client
          .from('session_queues')
          .update({'status_antrean': 'batal'})
          .eq('child_id', childId)
          .eq('status_antrean', 'menunggu');
    } on PostgrestException catch (e) {
      throw DataSyncException('Gagal menghapus profil anak: ${e.message}');
    }
  }

  @override
  Future<AppUser> updateParentInfo({
    required String parentId,
    required String fullName,
    required String whatsappNumber,
  }) async {
    final normWa = SupabaseMappers.normalizePhone(whatsappNumber);

    try {
      await _client.rpc(
        'rpc_kader_update_parent_profile',
        params: {
          'p_parent_id': parentId,
          'p_nama_lengkap': fullName.trim(),
          'p_no_whatsapp': normWa,
        },
      );

      final refreshed = await _client
          .from('profiles')
          .select()
          .eq('id', parentId)
          .single();
      return SupabaseMappers.mapProfile(refreshed);
    } on PostgrestException catch (e) {
      throw ValidationException(
        e.message.contains('rpc_kader_update_parent_profile')
            ? 'Jalankan terlebih dahulu skrip supabase_patch_multi_anak.sql di Supabase SQL Editor untuk mengaktifkan ubah nomor WA Orang Tua.'
            : e.message,
      );
    }
  }

  @override
  Future<QueueEntry> enqueueChildToTodaySession({
    required String childId,
    required String posyanduId,
  }) async {
    final resolvedPosyanduId = await _resolvePosyanduUuid(posyanduId);
    if (resolvedPosyanduId == null) {
      throw const ValidationException('Posko Posyandu aktif belum ditemukan.');
    }

    // Cari sesi yang sedang berlangsung atau terjadwal terdekat
    final sessionsRaw = await _client
        .from('posyandu_sessions')
        .select('id, status_sesi, tanggal_pelaksanaan')
        .eq('posyandu_id', resolvedPosyanduId)
        .inFilter('status_sesi', ['berlangsung', 'terjadwal'])
        .order('tanggal_pelaksanaan', ascending: true);

    final sessions = (sessionsRaw as List<dynamic>)
        .cast<Map<String, dynamic>>();
    if (sessions.isEmpty) {
      throw const NotFoundException(
        'Belum ada jadwal sesi Posyandu aktif atau mendatang. Silakan buat jadwal terlebih dahulu di tab Jadwal.',
      );
    }

    final active = sessions.where((s) => s['status_sesi'] == 'berlangsung');
    final targetSessionId =
        (active.isNotEmpty ? active.first : sessions.first)['id'] as String;

    final existingQueue = await _client
        .from('session_queues')
        .select('id, status_antrean')
        .eq('session_id', targetSessionId)
        .eq('child_id', childId)
        .maybeSingle();

    if (existingQueue == null) {
      await _client.from('session_queues').insert({
        'session_id': targetSessionId,
        'child_id': childId,
        'status_antrean': 'menunggu',
        'layanan_direncanakan': 'Penimbangan & Antropometri',
        'ingatkan_whatsapp': true,
        'waktu_kedatangan': DateTime.now().toUtc().toIso8601String(),
        'registered_by': _client.auth.currentUser?.id,
      });
    } else if (existingQueue['status_antrean'] == 'batal') {
      await _client
          .from('session_queues')
          .update({'status_antrean': 'menunggu'})
          .eq('id', existingQueue['id'] as String);
    }

    final viewRow = await _client
        .from('v_antrean_balita')
        .select()
        .eq('session_id', targetSessionId)
        .eq('child_id', childId)
        .single();

    return SupabaseMappers.mapQueueView(viewRow);
  }
}
