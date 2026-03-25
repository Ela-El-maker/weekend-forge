import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_navigation.dart';
import '../../services/terminal_effects_service.dart';
import '../../core/di/injection.dart';
import '../providers/project_notifier.dart';

class CaptureScreen extends ConsumerStatefulWidget {
  const CaptureScreen({super.key});

  @override
  ConsumerState<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends ConsumerState<CaptureScreen>
    with SingleTickerProviderStateMixin {
  int _captureMode = 0; // 0=text, 1=photo, 2=voice, 3=url
  final _textCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();
  // _isProcessing removed — state is tracked via _processingStatus
  String? _processingStatus;
  String? _capturedContent;
  String _selectedType = 'concept';
  bool _isSaved = false;

  // Voice
  final SpeechToText _speech = SpeechToText();
  bool _speechAvailable = false;
  bool _isListening = false;
  String _voiceTranscript = '';

  // Photo
  final ImagePicker _picker = ImagePicker();
  XFile? _capturedImage;

  late AnimationController _animController;

  final List<String> _entryTypes = [
    'concept',
    'how_it_works',
    'gotcha',
    'reference',
    'question',
    'constraint',
    'implementation',
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    _speechAvailable = await _speech.initialize(
      onError: (_) => setState(() => _isListening = false),
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          setState(() => _isListening = false);
        }
      },
    );
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _urlCtrl.dispose();
    _animController.dispose();
    _speech.stop();
    super.dispose();
  }

  Future<void> _capturePhoto() async {
    try {
      setState(() {
        _processingStatus = 'OPENING_CAMERA...';
      });
      final image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (image != null) {
        setState(() {
          _capturedImage = image;
          _processingStatus = 'IMAGE_CAPTURED // OCR_QUEUED';
          _capturedContent =
              'Photo captured: ${image.name}\n[OCR processing queued — content will be extracted when synced]';
        });
      }
    } catch (e) {
      setState(() => _processingStatus = '!ERR: Camera unavailable');
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      setState(() {
        _processingStatus = 'OPENING_GALLERY...';
      });
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (image != null) {
        setState(() {
          _capturedImage = image;
          _processingStatus = 'IMAGE_SELECTED // OCR_QUEUED';
          _capturedContent =
              'Photo selected: ${image.name}\n[OCR processing queued]';
        });
      }
    } catch (e) {
      setState(() => _processingStatus = '!ERR: Gallery unavailable');
    }
  }

  Future<void> _startVoice() async {
    if (!_speechAvailable) {
      setState(() => _processingStatus = '!ERR: Microphone unavailable');
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _isListening = true;
      _voiceTranscript = '';
      _processingStatus = 'RECORDING...';
    });
    await _speech.listen(
      onResult: (result) {
        setState(() {
          _voiceTranscript = result.recognizedWords;
          if (result.finalResult) {
            _isListening = false;
            _capturedContent = _voiceTranscript;
            _processingStatus = 'TRANSCRIPTION_COMPLETE';
          }
        });
      },
      listenFor: const Duration(seconds: 60),
      pauseFor: const Duration(seconds: 3),
    );
  }

  Future<void> _stopVoice() async {
    await _speech.stop();
    HapticFeedback.lightImpact();
    setState(() {
      _isListening = false;
      if (_voiceTranscript.isNotEmpty) {
        _capturedContent = _voiceTranscript;
        _processingStatus = 'TRANSCRIPTION_COMPLETE';
      }
    });
  }

  Future<void> _processUrl() async {
    final url = _urlCtrl.text.trim();
    if (url.isEmpty) return;
    setState(() {
      _processingStatus = 'EXTRACTING_URL...';
    });
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      _capturedContent =
          'URL: $url\n[Content extraction queued — will be summarized when synced]';
      _processingStatus = 'URL_QUEUED';
    });
  }

  Future<void> _saveEntry() async {
    final content = _captureMode == 0
        ? _textCtrl.text.trim()
        : _captureMode == 3
        ? (_capturedContent ?? _urlCtrl.text.trim())
        : (_capturedContent ?? '');

    if (content.isEmpty) return;
    HapticFeedback.mediumImpact();

    final projectId =
        ref.read(projectNotifierProvider).activeProject?.id ?? 'local';
    final entry = {
      'id': 'entry_${DateTime.now().millisecondsSinceEpoch}',
      'projectId': projectId,
      'type': _selectedType,
      'content': content,
      'inputMethod': ['text', 'photo', 'voice', 'url'][_captureMode],
      'researchValue': 0,
      'timestamp': DateTime.now().toIso8601String(),
    };

    await ref.read(localStorageServiceProvider).addVaultEntry(entry);
    setState(() {
      _isSaved = true;
    });
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      _textCtrl.clear();
      _urlCtrl.clear();
      setState(() {
        _isSaved = false;
        _capturedContent = null;
        _capturedImage = null;
        _processingStatus = null;
        _voiceTranscript = '';
      });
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
              child: Column(
                children: [
                  _buildHeader(),
                  _buildModeSelector(),
                  Expanded(child: _buildCaptureArea()),
                  _buildTypeSelector(),
                  _buildSaveBar(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: MainShell.buildNavBar(context, 1),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: Row(
        children: [
          const Text(
            '[CAPTURE_INPUT]',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 13,
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const Spacer(),
          if (_processingStatus != null)
            Text(
              _processingStatus!,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 9,
                color: AppTheme.amber,
                letterSpacing: 0.5,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildModeSelector() {
    final modes = [
      ('TEXT', Icons.keyboard, 0),
      ('PHOTO', Icons.camera_alt, 1),
      ('VOICE', Icons.mic, 2),
      ('URL', Icons.link, 3),
    ];
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: Row(
        children: modes.map((m) {
          final isActive = _captureMode == m.$3;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() {
                _captureMode = m.$3;
                _capturedContent = null;
                _processingStatus = null;
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppTheme.primaryContainer
                      : Colors.transparent,
                  border: Border(
                    top: isActive
                        ? const BorderSide(color: AppTheme.primary, width: 2)
                        : BorderSide.none,
                    right: m.$3 < 3
                        ? const BorderSide(color: AppTheme.gridLine, width: 1)
                        : BorderSide.none,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      m.$2,
                      size: 16,
                      color: isActive ? AppTheme.primary : AppTheme.textMuted,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      m.$1,
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: isActive ? AppTheme.primary : AppTheme.textMuted,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCaptureArea() {
    switch (_captureMode) {
      case 0:
        return _buildTextCapture();
      case 1:
        return _buildPhotoCapture();
      case 2:
        return _buildVoiceCapture();
      case 3:
        return _buildUrlCapture();
      default:
        return _buildTextCapture();
    }
  }

  Widget _buildTextCapture() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '// ENTER_RESEARCH_NOTE',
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
                controller: _textCtrl,
                maxLines: null,
                expands: true,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 13,
                  color: AppTheme.textPrimary,
                  height: 1.6,
                ),
                decoration: const InputDecoration(
                  hintText: 'Type your research note here...',
                  hintStyle: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 13,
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
    );
  }

  Widget _buildPhotoCapture() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (_capturedImage != null) ...[
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.primary),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.image,
                        size: 48,
                        color: AppTheme.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _capturedImage!.name,
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '[OCR_QUEUED]',
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 10,
                          color: AppTheme.amber,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ] else
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  border: Border.all(
                    color: AppTheme.border,
                    style: BorderStyle.solid,
                  ),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.camera_alt,
                        size: 48,
                        color: AppTheme.textMuted,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'NO_IMAGE_CAPTURED',
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 11,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildActionBtn('> CAMERA', _capturePhoto)),
              const SizedBox(width: 8),
              Expanded(
                child: _buildActionBtn(
                  '> GALLERY',
                  _pickFromGallery,
                  secondary: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceCapture() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.surface,
                border: Border.all(
                  color: _isListening ? AppTheme.primary : AppTheme.border,
                ),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (_isListening) ...[
                    const Text(
                      '● REC',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 14,
                        color: AppTheme.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Expanded(
                    child: SingleChildScrollView(
                      child: Text(
                        _voiceTranscript.isEmpty
                            ? (_isListening
                                  ? 'Listening...'
                                  : '// HOLD_TO_RECORD')
                            : _voiceTranscript,
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 13,
                          color: _voiceTranscript.isEmpty
                              ? AppTheme.textMuted
                              : AppTheme.textPrimary,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTapDown: (_) => _startVoice(),
            onTapUp: (_) => _stopVoice(),
            onTapCancel: () => _stopVoice(),
            child: Container(
              width: double.infinity,
              height: 56,
              color: _isListening ? AppTheme.error : AppTheme.primary,
              child: Center(
                child: Text(
                  _isListening
                      ? '● RECORDING — RELEASE TO STOP'
                      : '> HOLD TO RECORD',
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 12,
                    color: AppTheme.background,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUrlCapture() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '// PASTE_URL',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 10,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surface,
              border: Border.all(color: AppTheme.border),
            ),
            child: Row(
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    '>',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 14,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _urlCtrl,
                    keyboardType: TextInputType.url,
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      color: AppTheme.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'https://...',
                      hintStyle: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildActionBtn('> EXTRACT_CONTENT', _processUrl),
          if (_capturedContent != null) ...[
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  border: Border.all(color: AppTheme.primary),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _capturedContent!,
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                      height: 1.6,
                    ),
                  ),
                ),
              ),
            ),
          ] else
            const Spacer(),
        ],
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Container(
      height: 40,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        itemCount: _entryTypes.length,
        itemBuilder: (context, i) {
          final isSelected = _selectedType == _entryTypes[i];
          return GestureDetector(
            onTap: () => setState(() => _selectedType = _entryTypes[i]),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.primaryContainer
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppTheme.primary : AppTheme.border,
                ),
              ),
              child: Text(
                _entryTypes[i].toUpperCase(),
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? AppTheme.primary : AppTheme.textMuted,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSaveBar() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: GestureDetector(
        onTap: _isSaved ? null : _saveEntry,
        child: Container(
          width: double.infinity,
          height: 44,
          color: _isSaved ? AppTheme.successMuted : AppTheme.primary,
          child: Center(
            child: Text(
              _isSaved ? '✓ SAVED_TO_VAULT' : '> SAVE_TO_VAULT',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _isSaved ? AppTheme.primary : AppTheme.background,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionBtn(
    String label,
    VoidCallback onTap, {
    bool secondary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 44,
        decoration: BoxDecoration(
          color: secondary ? Colors.transparent : AppTheme.primary,
          border: secondary ? Border.all(color: AppTheme.border) : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: secondary ? AppTheme.textSecondary : AppTheme.background,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}
