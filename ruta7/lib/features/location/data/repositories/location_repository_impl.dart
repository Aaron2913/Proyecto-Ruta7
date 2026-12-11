import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/location_permission_handler.dart';
import '../datasources/location_remote_data_source.dart';

class LocationRepositoryImpl implements LocationRepository {
  const LocationRepositoryImpl(
    this._dataSource,
    this._permissionHandler,
  );

  final LocationRemoteDataSource _dataSource;
  final LocationPermissionHandler _permissionHandler;

  @override
  Future<bool> ensurePermission() =>
      _permissionHandler.ensurePermission();

  @override
  Future<LocationEntity> getCurrentLocation() =>
      _dataSource.getCurrentLocation();

  @override
  Future<bool> isServiceEnabled() => _dataSource.isServiceEnabled();

  @override
  Future<void> stopWatching() async {}

  @override
  Stream<LocationEntity> watchLocation() => _dataSource.watchLocation();
}
