import 'package:dio/dio.dart';

abstract class VaultRemoteDataSource {
  // TODO: Add methods
}

class VaultRemoteDataSourceImpl implements VaultRemoteDataSource {
  final Dio dio;
  VaultRemoteDataSourceImpl(this.dio);
}
