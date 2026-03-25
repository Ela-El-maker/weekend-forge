import 'package:dio/dio.dart';

abstract class AiRemoteDataSource {
  Future<Map<String, dynamic>> synthesize(Map<String, dynamic> data);
  Future<Map<String, dynamic>> reflect(Map<String, dynamic> data);
  Future<Map<String, dynamic>> evaluateJudgement(Map<String, dynamic> data);
  Future<Map<String, dynamic>> generateJudgementQuestions(Map<String, dynamic> data);
}

class AiRemoteDataSourceImpl implements AiRemoteDataSource {
  final Dio dio;
  AiRemoteDataSourceImpl(this.dio);

  @override
  Future<Map<String, dynamic>> synthesize(Map<String, dynamic> data) async {
    final res = await dio.post('/synthesize', data: data);
    return res.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> reflect(Map<String, dynamic> data) async {
    final res = await dio.post('/reflect', data: data);
    return res.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> evaluateJudgement(Map<String, dynamic> data) async {
    final res = await dio.post('/evaluate', data: data);
    return res.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> generateJudgementQuestions(Map<String, dynamic> data) async {
    final res = await dio.post('/judgement/questions', data: data);
    return res.data as Map<String, dynamic>;
  }
}
