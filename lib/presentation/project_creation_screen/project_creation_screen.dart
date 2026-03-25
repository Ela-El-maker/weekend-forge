import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../../routes/app_routes.dart';
import '../providers/project_notifier.dart';
import '../../services/terminal_effects_service.dart';

class ProjectCreationScreen extends ConsumerStatefulWidget {
  const ProjectCreationScreen({super.key});

  @override
  ConsumerState<ProjectCreationScreen> createState() => _ProjectCreationScreenState();
}

class _ProjectCreationScreenState extends ConsumerState<ProjectCreationScreen>
    with SingleTickerProviderStateMixin {
  int _step = 0; // 0=source, 1=details, 2=baseline, 3=confirm
  bool _isCustom = false;
  bool _isCreating = false;

  // Form data
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _domain = 'networking';
  int _tier = 1;
  int _researchDays = 5;
  String _baselineNetwork = '';
  String _baselineSocket = '';
  String _baselineFirstLine = '';

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  final List<String> _domains = [
    'networking',
    'systems',
    'databases',
    'algorithms',
    'web',
    'cli',
    'compilers',
    'security',
  ];

  final List<Map<String, dynamic>> _challengeLibrary = [
    {
      'name': 'TCP Echo Server',
      'domain': 'networking',
      'tier': 2,
      'desc': 'Build a TCP server that echoes data back',
    },
    {
      'name': 'In-Memory KV Store',
      'domain': 'databases',
      'tier': 2,
      'desc': 'Redis-like GET/SET/DEL store',
    },
    {
      'name': 'HTTP/1.1 Static Server',
      'domain': 'networking',
      'tier': 3,
      'desc': 'Serve static files over HTTP',
    },
    {
      'name': 'Shell in C',
      'domain': 'systems',
      'tier': 3,
      'desc': 'POSIX shell with pipes and redirects',
    },
    {
      'name': 'JSON Parser',
      'domain': 'compilers',
      'tier': 2,
      'desc': 'Parse JSON without libraries',
    },
    {
      'name': 'CLI Task Manager',
      'domain': 'cli',
      'tier': 1,
      'desc': 'Todo app with file persistence',
    },
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fadeAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_step < 3) {
      _animController.reset();
      setState(() => _step++);
      _animController.forward();
    } else {
      _createProject();
    }
  }

  void _prevStep() {
    if (_step > 0) {
      _animController.reset();
      setState(() => _step--);
      _animController.forward();
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _createProject() async {
    HapticFeedback.mediumImpact();
    setState(() => _isCreating = true);

    final baseline = {
      'network_experience': _baselineNetwork,
      'socket_knowledge': _baselineSocket,
      'first_line': _baselineFirstLine,
    };

    await ref.read(projectNotifierProvider.notifier).createProject(
      title: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      domain: _domain,
      tier: _tier,
      mode: 'challenge',
      researchDays: _researchDays,
      baseline: baseline,
    );
    
    if (!mounted) return;
    setState(() => _isCreating = false);

    final projectState = ref.read(projectNotifierProvider);
    if (projectState.error == null && projectState.activeProject != null) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.homeScreen,
        (r) => false,
      );
    } else {
      // In a real app we'd show the error, here we can just pop
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: ${projectState.error}')));
    }
  }

  void _selectChallenge(Map<String, dynamic> challenge) {
    _nameCtrl.text = challenge['name'] as String;
    _descCtrl.text = challenge['desc'] as String;
    _domain = challenge['domain'] as String;
    _tier = challenge['tier'] as int;
    _isCustom = false;
    _nextStep();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          ScanlineOverlay(
            child: SafeArea(
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: _buildStep(),
                    ),
                  ),
                  _buildFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final stepLabels = ['SOURCE', 'DETAILS', 'BASELINE', 'CONFIRM'];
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
              const Text(
                '[NEW_PROJECT]',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 13,
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              Text(
                '${_step + 1}/4',
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 11,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(
              4,
              (i) => Expanded(
                child: Container(
                  height: 3,
                  margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
                  color: i <= _step ? AppTheme.primary : AppTheme.border,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            stepLabels[_step],
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 9,
              color: AppTheme.textMuted,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return _buildSourceStep();
      case 1:
        return _buildDetailsStep();
      case 2:
        return _buildBaselineStep();
      case 3:
        return _buildConfirmStep();
      default:
        return _buildSourceStep();
    }
  }

  Widget _buildSourceStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '// SELECT_SOURCE',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 10,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () {
              setState(() => _isCustom = false);
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: !_isCustom
                    ? AppTheme.primaryContainer
                    : AppTheme.surface,
                border: Border.all(
                  color: !_isCustom ? AppTheme.primary : AppTheme.border,
                ),
              ),
              child: const Row(
                children: [
                  Text(
                    '[FROM_LIBRARY]',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Spacer(),
                  Text(
                    'Curated challenges',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 10,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              setState(() => _isCustom = true);
              _nextStep();
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _isCustom ? AppTheme.primaryContainer : AppTheme.surface,
                border: Border.all(
                  color: _isCustom ? AppTheme.primary : AppTheme.border,
                ),
              ),
              child: const Row(
                children: [
                  Text(
                    '[CUSTOM_CHALLENGE]',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      color: AppTheme.amber,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Spacer(),
                  Text(
                    'Define your own',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 10,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!_isCustom) ...[
            const SizedBox(height: 20),
            const Text(
              '// CHALLENGE_LIBRARY',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 10,
                color: AppTheme.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            ..._challengeLibrary.map(
              (c) => GestureDetector(
                onTap: () => _selectChallenge(c),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c['name'] as String,
                              style: const TextStyle(
                                fontFamily: 'JetBrains Mono',
                                fontSize: 12,
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              c['desc'] as String,
                              style: const TextStyle(
                                fontFamily: 'JetBrains Mono',
                                fontSize: 10,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Tier ${c['tier']}',
                            style: const TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 9,
                              color: AppTheme.amber,
                            ),
                          ),
                          Text(
                            c['domain'] as String,
                            style: const TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 9,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailsStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '// PROJECT_DETAILS',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 10,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          _buildFormField(_nameCtrl, 'PROJECT_NAME', 'e.g. TCP Echo Server'),
          const SizedBox(height: 12),
          _buildFormField(
            _descCtrl,
            'DESCRIPTION',
            'What are you building?',
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          const Text(
            'DOMAIN',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 9,
              color: AppTheme.textMuted,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _domains
                .map(
                  (d) => GestureDetector(
                    onTap: () => setState(() => _domain = d),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _domain == d
                            ? AppTheme.primaryContainer
                            : Colors.transparent,
                        border: Border.all(
                          color: _domain == d
                              ? AppTheme.primary
                              : AppTheme.border,
                        ),
                      ),
                      child: Text(
                        d.toUpperCase(),
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 9,
                          color: _domain == d
                              ? AppTheme.primary
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          const Text(
            'TIER',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 9,
              color: AppTheme.textMuted,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [1, 2, 3, 4]
                .map(
                  (t) => Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _tier = t),
                      child: Container(
                        margin: EdgeInsets.only(right: t < 4 ? 6 : 0),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: _tier == t
                              ? AppTheme.primaryContainer
                              : Colors.transparent,
                          border: Border.all(
                            color: _tier == t
                                ? AppTheme.primary
                                : AppTheme.border,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'T$t',
                            style: TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _tier == t
                                  ? AppTheme.primary
                                  : AppTheme.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          const Text(
            'RESEARCH_DAYS',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 9,
              color: AppTheme.textMuted,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [3, 5, 7]
                .map(
                  (d) => Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _researchDays = d),
                      child: Container(
                        margin: EdgeInsets.only(right: d < 7 ? 6 : 0),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: _researchDays == d
                              ? AppTheme.primaryContainer
                              : Colors.transparent,
                          border: Border.all(
                            color: _researchDays == d
                                ? AppTheme.primary
                                : AppTheme.border,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '$d days',
                            style: TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 11,
                              color: _researchDays == d
                                  ? AppTheme.primary
                                  : AppTheme.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBaselineStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '// PRE_RESEARCH_BASELINE',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 10,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'AI uses your baseline to calibrate Judgement Day difficulty.',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 10,
              color: AppTheme.textMuted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          _buildBaselineQuestion(
            'Have you ever written a network program in any language?',
            ['Never', 'Once or twice', 'Yes, regularly'],
            _baselineNetwork,
            (v) => setState(() => _baselineNetwork = v),
          ),
          const SizedBox(height: 16),
          _buildBaselineQuestion(
            'Can you explain what a socket is without looking it up?',
            ['No', 'Roughly', 'Yes, precisely'],
            _baselineSocket,
            (v) => setState(() => _baselineSocket = v),
          ),
          const SizedBox(height: 16),
          const Text(
            'In one sentence — what does a TCP server actually do?',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 12,
              color: AppTheme.textPrimary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '(Required. Your words. No looking it up.)',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 9,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surface,
              border: Border.all(color: AppTheme.border),
            ),
            child: TextField(
              onChanged: (v) => _baselineFirstLine = v,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 12,
                color: AppTheme.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: 'A TCP server...',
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
        ],
      ),
    );
  }

  Widget _buildBaselineQuestion(
    String question,
    List<String> options,
    String selected,
    ValueChanged<String> onSelect,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 12,
            color: AppTheme.textPrimary,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        ...options.map(
          (opt) => GestureDetector(
            onTap: () => onSelect(opt),
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: selected == opt
                    ? AppTheme.primaryContainer
                    : AppTheme.surface,
                border: Border.all(
                  color: selected == opt ? AppTheme.primary : AppTheme.border,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected == opt
                          ? AppTheme.primary
                          : Colors.transparent,
                      border: Border.all(
                        color: selected == opt
                            ? AppTheme.primary
                            : AppTheme.border,
                        width: 2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    opt,
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 11,
                      color: selected == opt
                          ? AppTheme.primary
                          : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '// CONFIRM_PROJECT',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 10,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              border: Border.all(color: AppTheme.primary),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildConfirmRow(
                  'NAME',
                  _nameCtrl.text.isEmpty ? '(not set)' : _nameCtrl.text,
                ),
                const SizedBox(height: 8),
                _buildConfirmRow('DOMAIN', _domain.toUpperCase()),
                const SizedBox(height: 8),
                _buildConfirmRow('TIER', 'Tier $_tier'),
                const SizedBox(height: 8),
                _buildConfirmRow('RESEARCH_DAYS', '$_researchDays days'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryContainer,
              border: Border.all(color: AppTheme.primary),
            ),
            child: const Text(
              'Project will enter RESEARCHING state.\nResearch tracking and coverage scoring will begin.',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 11,
                color: AppTheme.textSecondary,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmRow(String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 9,
              color: AppTheme.textMuted,
              letterSpacing: 1,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 12,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormField(
    TextEditingController ctrl,
    String label,
    String hint, {
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 9,
            color: AppTheme.textMuted,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border.all(color: AppTheme.border),
          ),
          child: TextField(
            controller: ctrl,
            maxLines: maxLines,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 12,
              color: AppTheme.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 12,
                color: AppTheme.textMuted,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    final isLast = _step == 3;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _prevStep,
            child: Container(
              width: 80,
              height: 44,
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.border),
              ),
              child: const Center(
                child: Text(
                  '< BACK',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 11,
                    color: AppTheme.textMuted,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: _isCreating ? null : _nextStep,
              child: Container(
                height: 44,
                color: _isCreating ? AppTheme.primaryMuted : AppTheme.primary,
                child: Center(
                  child: _isCreating
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: AppTheme.background,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          isLast ? '> CREATE_PROJECT' : '> CONTINUE',
                          style: const TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 12,
                            color: AppTheme.background,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}