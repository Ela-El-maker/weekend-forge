import 'package:dio/dio.dart';

abstract class BuildLogRemoteDataSource {
  // TODO: Add methods
}

class BuildLogRemoteDataSourceImpl implements BuildLogRemoteDataSource {
  final Dio dio;
  BuildLogRemoteDataSourceImpl(this.dio);
}
