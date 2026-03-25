import 'dart:async';
import '../core/services/aiIntegrations/chat_completion_service.dart';

/// Service that queries Perplexity to surface missing research angles
/// for vault entry topics before synthesis.
class PerplexityResearchService {
  static PerplexityResearchService? _instance;

  PerplexityResearchService._();

  static PerplexityResearchService get instance {
    _instance ??= PerplexityResearchService._();
    return _instance!;
  }

  /// Query Perplexity for missing research angles given a topic and existing entries.
  /// Returns a list of suggested research angles/gaps.
  Future<List<String>> getMissingAngles({
    required String topic,
    required List<String> existingEntries,
  }) async {
    try {
      final entriesSummary = existingEntries.take(5).join('\n- ');
      final prompt =
          '''You are a research gap analyzer for a focused sprint project.

Topic: "$topic"

Existing research notes:
- $entriesSummary

Identify 3-4 MISSING research angles or knowledge gaps that are NOT covered by the existing notes above.
Be specific and actionable. Format as a JSON array of short strings (max 15 words each).
Example: ["Error handling edge cases not documented", "Performance benchmarks missing", "Security implications unexplored"]

Return ONLY the JSON array, nothing else.''';

      final response = await getChatCompletion(
        'PERPLEXITY',
        'perplexity/sonar-pro',
        [
          {
            'role': 'system',
            'content':
                'You are a research gap analyzer. Return only valid JSON arrays.',
          },
          {'role': 'user', 'content': prompt},
        ],
        parameters: {
          'temperature': 0.3,
          'max_tokens': 300,
          'web_search_options': {'search_context_size': 'medium'},
        },
      );

      final content =
          response['choices']?[0]?['message']?['content'] as String? ?? '';
      return _parseAngles(content);
    } catch (e) {
      return _fallbackAngles(topic);
    }
  }

  List<String> _parseAngles(String content) {
    try {
      // Extract JSON array from response
      final start = content.indexOf('[');
      final end = content.lastIndexOf(']');
      if (start == -1 || end == -1) return [];
      final jsonStr = content.substring(start, end + 1);

      // Simple manual parse for array of strings
      final items = <String>[];
      final cleaned = jsonStr
          .replaceAll('[', '')
          .replaceAll(']', '')
          .split(',');
      for (final item in cleaned) {
        final trimmed = item.trim().replaceAll('"', '').replaceAll("'", '');
        if (trimmed.isNotEmpty) items.add(trimmed);
      }
      return items.take(4).toList();
    } catch (_) {
      return [];
    }
  }

  List<String> _fallbackAngles(String topic) {
    return [
      'Error handling and edge cases for $topic',
      'Performance benchmarks and optimization strategies',
      'Security considerations and threat model',
      'Testing strategies and validation approaches',
    ];
  }
}
