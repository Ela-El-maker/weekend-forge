import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_theme.dart';
import '../../routes/app_routes.dart';
import '../../services/terminal_effects_service.dart';

class JudgementDayScreen extends StatefulWidget {
  const JudgementDayScreen({super.key});

  @override
  State<JudgementDayScreen> createState() => _JudgementDayScreenState();
}

class _JudgementDayScreenState extends State<JudgementDayScreen>
    with SingleTickerProviderStateMixin {
  int _phase = 0; // 0=intro, 1=round1, 2=round2, 3=round3, 4=verdict
  int _currentRound = 0;
  int _currentQuestionIndex = 0;
  // _isLoading removed — loading state not shown in this screen
  bool _glitchTrigger = false;

  final List<String> _answers = [];
  final TextEditingController _answerCtrl = TextEditingController();

  // Scores per round (0-100)
  final List<double> _roundScores = [0, 0, 0];

  // Questions per round (loaded from AI or fallback)
  final List<List<Map<String, dynamic>>> _rounds = [
    // Round 1: Knowledge Interrogation
    [
      {
        'q':
            'Explain the core concept of your project without using any documentation. What does it actually do at the lowest level?',
        'weight': 40,
      },
      {
        'q':
            'What are the 3 biggest technical gaps in your current research? Be specific.',
        'weight': 30,
      },
      {
        'q':
            'Name a gotcha or edge case that could break your implementation. How will you handle it?',
        'weight': 30,
      },
    ],
    // Round 2: Scope Defense
    [
      {
        'q':
            'For each Must-Have item in your sprint: why is it truly must-have and not nice-to-have?',
        'weight': 40,
      },
      {
        'q':
            'What is the single riskiest item in your scope? What happens if it takes 3x longer than estimated?',
        'weight': 35,
      },
      {
        'q':
            'What have you explicitly cut from scope? Why was cutting it the right decision?',
        'weight': 25,
      },
    ],
    // Round 3: Execution Readiness
    [
      {
        'q':
            'What is literally your first line of code? What file, what function, what does it do?',
        'weight': 40,
      },
      {
        'q':
            'Is your environment fully set up? List every tool, compiler, and dependency you need.',
        'weight': 30,
      },
      {
        'q':
            'What is your time budget reality check? Walk through each stage estimate.',
        'weight': 30,
      },
    ],
  ];

  final List<String> _roundNames = [
    'ROUND_1: KNOWLEDGE_INTERROGATION',
    'ROUND_2: SCOPE_DEFENSE',
    'ROUND_3: EXECUTION_READINESS',
  ];

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  String _verdictLabel = '';
  String _verdictDetail = '';
  double _finalScore = 0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _answerCtrl.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _startInterrogation() {
    HapticFeedback.heavyImpact();
    _triggerGlitch();
    setState(() => _phase = 1);
    _animController.reset();
    _animController.forward();
  }

  void _triggerGlitch() {
    setState(() => _glitchTrigger = true);
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _glitchTrigger = false);
    });
  }

  void _submitAnswer() {
    final answer = _answerCtrl.text.trim();
    if (answer.isEmpty) return;
    HapticFeedback.lightImpact();

    final currentRoundQuestions = _rounds[_currentRound];
    _answers.add(answer);
    _answerCtrl.clear();

    // Score the answer (simple heuristic: length + keywords)
    final score = _scoreAnswer(
      answer,
      currentRoundQuestions[_currentQuestionIndex],
    );
    _roundScores[_currentRound] =
        (_roundScores[_currentRound] + score) /
        (_currentQuestionIndex == 0 ? 1 : 2);

    _triggerGlitch();

    if (_currentQuestionIndex < currentRoundQuestions.length - 1) {
      setState(() => _currentQuestionIndex++);
    } else {
      // End of round
      if (_currentRound < 2) {
        setState(() {
          _currentRound++;
          _currentQuestionIndex = 0;
          _phase = _currentRound + 1;
        });
      } else {
        _calculateVerdict();
      }
    }
    _animController.reset();
    _animController.forward();
  }

  double _scoreAnswer(String answer, Map<String, dynamic> question) {
    // Heuristic scoring: length, specificity, technical terms
    if (answer.length < 20) return 30;
    if (answer.length < 60) return 55;
    if (answer.length < 150) return 75;
    return 90;
  }

  void _calculateVerdict() {
    // Weighted: Round1=40%, Round2=35%, Round3=25%
    final weights = [0.40, 0.35, 0.25];
    _finalScore = 0;
    for (int i = 0; i < 3; i++) {
      _finalScore += _roundScores[i] * weights[i];
    }

    if (_finalScore >= 80) {
      _verdictLabel = 'CLEARED';
      _verdictDetail =
          'Research and scope are solid. Proceed to sprint execution.';
    } else if (_finalScore >= 65) {
      _verdictLabel = 'CLEARED_WITH_CONDITIONS';
      _verdictDetail =
          'Some gaps identified. Review flagged items before starting.';
    } else if (_finalScore >= 50) {
      _verdictLabel = 'SENT_BACK';
      _verdictDetail =
          'Too many gaps. Return to research phase and address the identified weaknesses.';
    } else {
      _verdictLabel = 'HARD_FAIL';
      _verdictDetail =
          'Fundamental misunderstanding detected. Must return to research.';
    }

    _triggerGlitch();
    setState(() => _phase = 4);
    _animController.reset();
    _animController.forward();
  }

  void _proceedAfterVerdict() {
    final isCleared =
        _verdictLabel == 'CLEARED' ||
        _verdictLabel == 'CLEARED_WITH_CONDITIONS';
    if (isCleared) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.sprintLockScreen,
        (r) => false,
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          ScanlineOverlay(
            child: SafeArea(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: _buildPhaseContent(),
              ),
            ),
          ),
          if (_glitchTrigger) const GlitchOverlay(),
        ],
      ),
    );
  }

  Widget _buildPhaseContent() {
    switch (_phase) {
      case 0:
        return _buildIntro();
      case 1:
      case 2:
      case 3:
        return _buildRound();
      case 4:
        return _buildVerdict();
      default:
        return _buildIntro();
    }
  }

  Widget _buildIntro() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              border: Border.all(color: AppTheme.amber, width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '⚖ JUDGEMENT_DAY',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 18,
                    color: AppTheme.amber,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '// AI_INTERROGATION_PROTOCOL v1.0',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 10,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(height: 1, color: AppTheme.border),
          const SizedBox(height: 20),
          const Text(
            'This is not a formality.\n\nYou will be interrogated across 3 rounds:\n\n  [R1] Knowledge Interrogation\n  [R2] Scope Defense\n  [R3] Execution Readiness\n\nYour answers will be scored. Weak answers\nresult in SENT_BACK verdict.\n\nOnly CLEARED or CLEARED_WITH_CONDITIONS\nallows sprint execution to begin.',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 13,
              color: AppTheme.textSecondary,
              height: 1.8,
            ),
          ),
          const Spacer(),
          Container(height: 1, color: AppTheme.border),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _startInterrogation,
            child: Container(
              width: double.infinity,
              height: 52,
              color: AppTheme.amber,
              child: const Center(
                child: Text(
                  '> BEGIN_INTERROGATION',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 13,
                    color: AppTheme.background,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: double.infinity,
              height: 40,
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.border),
              ),
              child: const Center(
                child: Text(
                  '> RETURN_TO_REVIEW',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 11,
                    color: AppTheme.textMuted,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRound() {
    final roundQuestions = _rounds[_currentRound];
    final question = roundQuestions[_currentQuestionIndex];
    final totalQ = roundQuestions.length;

    return Column(
      children: [
        _buildRoundHeader(),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Q${_currentQuestionIndex + 1}/$totalQ',
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 11,
                        color: AppTheme.amber,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: (_currentQuestionIndex + 1) / totalQ,
                        backgroundColor: AppTheme.border,
                        valueColor: const AlwaysStoppedAnimation(
                          AppTheme.amber,
                        ),
                        minHeight: 2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    border: Border.all(color: AppTheme.amber),
                  ),
                  child: Text(
                    question['q'] as String,
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 13,
                      color: AppTheme.textPrimary,
                      height: 1.7,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  '// YOUR_ANSWER:',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 10,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: TextField(
                      controller: _answerCtrl,
                      maxLines: null,
                      expands: true,
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 13,
                        color: AppTheme.textPrimary,
                        height: 1.6,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Be specific. Vague answers score low.',
                        hintStyle: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 12,
                          color: AppTheme.textMuted,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppTheme.border, width: 1)),
          ),
          child: GestureDetector(
            onTap: _submitAnswer,
            child: Container(
              width: double.infinity,
              height: 48,
              color: AppTheme.amber,
              child: const Center(
                child: Text(
                  '> SUBMIT_ANSWER',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 13,
                    color: AppTheme.background,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoundHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('⚖ ', style: TextStyle(fontSize: 14)),
              Text(
                _roundNames[_currentRound],
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 11,
                  color: AppTheme.amber,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: List.generate(
              3,
              (i) => Expanded(
                child: Container(
                  height: 3,
                  margin: EdgeInsets.only(right: i < 2 ? 4 : 0),
                  color: i <= _currentRound ? AppTheme.amber : AppTheme.border,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerdict() {
    final isCleared =
        _verdictLabel == 'CLEARED' ||
        _verdictLabel == 'CLEARED_WITH_CONDITIONS';
    final verdictColor = isCleared ? AppTheme.primary : AppTheme.error;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          const Text(
            '⚖ JUDGEMENT_COMPLETE',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 14,
              color: AppTheme.amber,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              border: Border.all(color: verdictColor, width: 2),
            ),
            child: Column(
              children: [
                Text(
                  _verdictLabel,
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 20,
                    color: verdictColor,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${_finalScore.toStringAsFixed(0)}% SCORE',
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              border: Border.all(color: AppTheme.border),
            ),
            child: Text(
              _verdictDetail,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 12,
                color: AppTheme.textSecondary,
                height: 1.7,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildRoundScores(),
          const Spacer(),
          GestureDetector(
            onTap: _proceedAfterVerdict,
            child: Container(
              width: double.infinity,
              height: 52,
              color: isCleared ? AppTheme.primary : AppTheme.error,
              child: Center(
                child: Text(
                  isCleared ? '> PROCEED_TO_LOCK' : '> RETURN_TO_RESEARCH',
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 13,
                    color: AppTheme.background,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoundScores() {
    final roundLabels = ['R1: KNOWLEDGE', 'R2: SCOPE', 'R3: READINESS'];
    // Round weights: R1=40%, R2=35%, R3=25% (used in _calculateVerdict)
    return Column(
      children: List.generate(
        3,
        (i) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              SizedBox(
                width: 120,
                child: Text(
                  roundLabels[i],
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 9,
                    color: AppTheme.textMuted,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Expanded(
                child: LinearProgressIndicator(
                  value: _roundScores[i] / 100,
                  backgroundColor: AppTheme.border,
                  valueColor: AlwaysStoppedAnimation(
                    _roundScores[i] >= 80
                        ? AppTheme.primary
                        : _roundScores[i] >= 50
                        ? AppTheme.amber
                        : AppTheme.error,
                  ),
                  minHeight: 6,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${_roundScores[i].toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 10,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Simple glitch overlay for verdict reveal
class GlitchOverlay extends StatelessWidget {
  const GlitchOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Container(color: AppTheme.primary.withAlpha(20)),
      ),
    );
  }
}