import '../../domain/repositories/i_vault_repository.dart';
import '../datasources/vault_remote_data_source.dart';

class VaultRepositoryImpl implements IVaultRepository {
  final VaultRemoteDataSource remoteDataSource;

  VaultRepositoryImpl(this.remoteDataSource);
}
