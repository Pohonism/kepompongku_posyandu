import '../../../../core/error/app_exception.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/posyandu.dart';
import '../domain/posyandu_repository.dart';

class MockPosyanduRepository implements PosyanduRepository {
  MockPosyanduRepository({required this._store});

  final MockDataStore _store;

  @override
  Future<List<Posyandu>> getPosyanduList() async {
    await Future<void>.delayed(const Duration(milliseconds: 340));
    return List<Posyandu>.unmodifiable(_store.posyanduList);
  }

  @override
  Future<Posyandu> getPosyanduById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    for (final item in _store.posyanduList) {
      if (item.id == id) return item;
    }
    throw const NotFoundException('Unit Posyandu tidak ditemukan.');
  }
}
