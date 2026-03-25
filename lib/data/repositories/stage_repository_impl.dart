import '../../domain/repositories/i_stage_repository.dart';
import '../datasources/stage_remote_data_source.dart';

class StageRepositoryImpl implements IStageRepository {
  final StageRemoteDataSource remoteDataSource;

  StageRepositoryImpl(this.remoteDataSource);
}
