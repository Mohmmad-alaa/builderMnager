import '../../../../core/error/guard.dart';
import '../../domain/entities/building.dart';
import '../../domain/repositories/buildings_repository.dart';
import '../datasources/buildings_remote_data_source.dart';

/// تنفيذ بعيد فقط. في المرحلة الخامسة يُضاف التخزين المحلي
/// ويصبح هذا المصدر مسؤولاً عن المزامنة لا عن القراءة المباشرة للواجهة.
class BuildingsRepositoryImpl implements BuildingsRepository {
  BuildingsRepositoryImpl(this._remote);

  final BuildingsRemoteDataSource _remote;

  @override
  Future<List<Building>> fetchBuildings() => guardAsync(_remote.fetchAll);

  @override
  Future<Building> createBuilding({
    required String name,
    required int floorsCount,
  }) => guardAsync(() => _remote.create(name: name, floorsCount: floorsCount));
}
