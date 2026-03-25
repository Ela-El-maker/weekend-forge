import 'package:dio/dio.dart';

abstract class StageRemoteDataSource {
  // TODO: Add methods
}

class StageRemoteDataSourceImpl implements StageRemoteDataSource {
  final Dio dio;
  StageRemoteDataSourceImpl(this.dio);
}
