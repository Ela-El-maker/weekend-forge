import os

features = ["vault", "stage", "build_log", "decision", "history", "ai"]

for feature in features:
    feature_cc = "".join(x.capitalize() for x in feature.split("_"))
    
    # Domain Interface
    domain_path = f"lib/domain/repositories/i_{feature}_repository.dart"
    with open(domain_path, "w") as f:
        f.write(f'''import '../../core/utils/result.dart';

abstract class I{feature_cc}Repository {{
  // TODO: Add methods
}}
''')

    # Data Source
    datasource_path = f"lib/data/datasources/{feature}_remote_data_source.dart"
    with open(datasource_path, "w") as f:
        f.write(f'''import 'package:dio/dio.dart';

abstract class {feature_cc}RemoteDataSource {{
  // TODO: Add methods
}}

class {feature_cc}RemoteDataSourceImpl implements {feature_cc}RemoteDataSource {{
  final Dio dio;
  {feature_cc}RemoteDataSourceImpl(this.dio);
}}
''')

    # Repository Impl
    repoimpl_path = f"lib/data/repositories/{feature}_repository_impl.dart"
    with open(repoimpl_path, "w") as f:
        f.write(f'''import '../../core/error/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/repositories/i_{feature}_repository.dart';
import '../datasources/{feature}_remote_data_source.dart';

class {feature_cc}RepositoryImpl implements I{feature_cc}Repository {{
  final {feature_cc}RemoteDataSource remoteDataSource;

  {feature_cc}RepositoryImpl(this.remoteDataSource);
}}
''')

print("Done")
