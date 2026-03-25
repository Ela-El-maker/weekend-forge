import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../theme/app_theme.dart';

class VaultQuickAddWidget extends StatefulWidget {
  final void Function(String content, String type) onAdd;

  const VaultQuickAddWidget({super.key, required this.onAdd});

  @override
  State<VaultQuickAddWidget> createState() => _VaultQuickAddWidgetState();
}

class _VaultQuickAddWidgetState extends State<VaultQuickAddWidget> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  String _selectedType = 'concept';
  bool _isExpanded = false;

  final List<_CaptureMethod> _methods = [
    _CaptureMethod(icon: Icons.edit_outlined, label: 'TEXT', type: 'text'),
    _CaptureMethod(icon: Icons.mic_outlined, label: 'VOICE', type: 'voice'),
    _CaptureMethod(
      icon: Icons.photo_camera_outlined,
      label: 'PHOTO',
      type: 'photo',
    ),
    _CaptureMethod(icon: Icons.link_rounded, label: 'URL', type: 'url'),
  ];

  final List<_EntryType> _types = [
    _EntryType(key: 'concept', label: 'CONCEPT', color: AppTheme.primary),
    _EntryType(
      key: 'how_it_works',
      label: 'HOW_IT_WORKS',
      color: AppTheme.researchColor,
    ),
    _EntryType(
      key: 'implementation_approach',
      label: 'APPROACH',
      color: AppTheme.success,
    ),
    _EntryType(key: 'gotcha', label: 'GOTCHA', color: AppTheme.amber),
    _EntryType(key: 'question', label: 'QUESTION', color: AppTheme.error),
    _EntryType(key: 'constraint', label: 'CONSTRAINT', color: AppTheme.amber),
    _EntryType(
      key: 'reference',
      label: 'REFERENCE',
      color: AppTheme.textSecondary,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    if (_controller.text.trim().isEmpty) return;
    widget.onAdd(_controller.text.trim(), _selectedType);
    _controller.clear();
    _focusNode.unfocus();
    setState(() => _isExpanded = false);
    HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(
          color: _isExpanded
              ? AppTheme.primary.withAlpha(150)
              : AppTheme.border,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          _buildMethodRow(),
          if (_isExpanded) ...[
            Container(height: 1, color: AppTheme.gridLine),
            _buildTextInput(),
            Container(height: 1, color: AppTheme.gridLine),
            _buildTypeSelector(),
            _buildSubmitRow(),
          ],
        ],
      ),
    );
  }

  Widget _buildMethodRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          ..._methods.map((m) => _buildMethodButton(m)),
          const Spacer(),
          if (!_isExpanded)
            GestureDetector(
              onTap: () {
                setState(() => _isExpanded = true);
                Future.delayed(const Duration(milliseconds: 100), () {
                  _focusNode.requestFocus();
                });
              },
              child: const Text(
                '// QUICK_CAPTURE...',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 10,
                  color: AppTheme.textMuted,
                  letterSpacing: 0.3,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMethodButton(_CaptureMethod method) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          if (method.type == 'text') {
            setState(() => _isExpanded = true);
            Future.delayed(const Duration(milliseconds: 100), () {
              _focusNode.requestFocus();
            });
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: AppTheme.surfaceVariant,
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(method.icon, size: 12, color: AppTheme.textSecondary),
              const SizedBox(width: 4),
              Text(
                method.label,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextInput() {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        maxLines: 4,
        minLines: 2,
        style: const TextStyle(
          fontFamily: 'JetBrains Mono',
          fontSize: 12,
          color: AppTheme.textPrimary,
          height: 1.6,
          letterSpacing: 0.2,
        ),
        decoration: const InputDecoration(
          hintText: '// WHAT_DID_YOU_LEARN_OR_DISCOVER?',
          hintStyle: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 11,
            color: AppTheme.textMuted,
            letterSpacing: 0.3,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
      child: SizedBox(
        height: 28,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _types.length,
          separatorBuilder: (_, __) => const SizedBox(width: 4),
          itemBuilder: (context, index) {
            final type = _types[index];
            final isSelected = _selectedType == type.key;
            return GestureDetector(
              onTap: () => setState(() => _selectedType = type.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isSelected
                      ? type.color.withAlpha(30)
                      : AppTheme.surfaceVariant,
                  border: Border.all(
                    color: isSelected
                        ? type.color.withAlpha(150)
                        : AppTheme.border,
                  ),
                ),
                child: Text(
                  type.label,
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 9,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? type.color : AppTheme.textMuted,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSubmitRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              setState(() => _isExpanded = false);
              _focusNode.unfocus();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.border),
              ),
              child: const Text(
                'CANCEL',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textMuted,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: _submit,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color: AppTheme.primaryContainer,
                border: Border.all(color: AppTheme.primary),
              ),
              child: const Text(
                '> COMMIT_ENTRY',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CaptureMethod {
  final IconData icon;
  final String label;
  final String type;
  const _CaptureMethod({
    required this.icon,
    required this.label,
    required this.type,
  });
}

class _EntryType {
  final String key;
  final String label;
  final Color color;
  const _EntryType({
    required this.key,
    required this.label,
    required this.color,
  });
}
