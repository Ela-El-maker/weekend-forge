import '../../domain/repositories/i_build_log_repository.dart';
import '../datasources/build_log_remote_data_source.dart';

class BuildLogRepositoryImpl implements IBuildLogRepository {
  final BuildLogRemoteDataSource remoteDataSource;

  BuildLogRepositoryImpl(this.remoteDataSource);
}
