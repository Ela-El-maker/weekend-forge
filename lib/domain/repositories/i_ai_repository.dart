import '../../core/utils/result.dart';

abstract class IAiRepository {
  Future<Result<Map<String, dynamic>>> synthesize(Map<String, dynamic> data);
  Future<Result<Map<String, dynamic>>> reflect(Map<String, dynamic> data);
  Future<Result<Map<String, dynamic>>> evaluateJudgement(Map<String, dynamic> data);
  Future<Result<Map<String, dynamic>>> generateJudgementQuestions(Map<String, dynamic> data);
}
