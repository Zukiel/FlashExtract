import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;

import '../models/flashcard.dart';
import '../models/study_folder.dart';
import 'theme.dart';

class LoginPage extends StatefulWidget {
  final Future<String?> Function(String username, String password) onLogin;
  final Future<String?> Function(String username, String password) onSignUp;

  const LoginPage({
    super.key,
    required this.onLogin,
    required this.onSignUp,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isSignUp = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    if (_submitting) return;
    setState(() {
      _isSignUp = !_isSignUp;
      _errorMessage = null;
      _confirmPasswordController.clear();
    });
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      setState(() => _errorMessage = 'Please enter your username and password.');
      return;
    }

    if (_isSignUp) {
      if (username.length < 3) {
        setState(
          () => _errorMessage = 'Username must be at least 3 characters.',
        );
        return;
      }
      if (password.length < 6) {
        setState(
          () => _errorMessage = 'Password must be at least 6 characters.',
        );
        return;
      }
      if (password != _confirmPasswordController.text) {
        setState(() => _errorMessage = 'Passwords do not match.');
        return;
      }
    }

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    final error = _isSignUp
        ? await widget.onSignUp(username, password)
        : await widget.onLogin(username, password);
    if (!mounted) return;

    setState(() {
      _submitting = false;
      _errorMessage = error;
    });
  }

  InputDecoration _fieldDecoration({
    required String label,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(
        prefixIcon,
        size: 18,
        color: AppColors.textSecondary,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.surfaceElevated,
      hoverColor: AppColors.surfaceHighlight,
      labelStyle: const TextStyle(
        fontSize: 13,
        color: AppColors.textSecondary,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.borderStrong),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.borderStrong),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.accentBorder,
          width: 1.6,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Container(
            padding: const EdgeInsets.fromLTRB(28, 34, 28, 24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderStrong),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accentBorder.withValues(alpha: 0.10),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: AppColors.accentMuted,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.accentBorder,
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    size: 34,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(color: AppColors.accentBorder),
                      ),
                      child: const Icon(
                        Icons.bolt,
                        size: 16,
                        color: AppColors.onAccent,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'FlashExtract',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.3,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _isSignUp ? 'Create an account' : 'Sign in to continue',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 26),
                TextField(
                  controller: _usernameController,
                  autofocus: true,
                  enabled: !_submitting,
                  textInputAction: TextInputAction.next,
                  style: const TextStyle(fontSize: 14, color: AppColors.ink),
                  onChanged: (_) {
                    if (_errorMessage != null) {
                      setState(() => _errorMessage = null);
                    }
                  },
                  decoration: _fieldDecoration(
                    label: 'Username',
                    prefixIcon: Icons.person_outline,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  enabled: !_submitting,
                  textInputAction: _isSignUp
                      ? TextInputAction.next
                      : TextInputAction.done,
                  style: const TextStyle(fontSize: 14, color: AppColors.ink),
                  onChanged: (_) {
                    if (_errorMessage != null) {
                      setState(() => _errorMessage = null);
                    }
                  },
                  onSubmitted: _isSignUp ? null : (_) => _submit(),
                  decoration: _fieldDecoration(
                    label: 'Password',
                    prefixIcon: Icons.lock_outline,
                    suffixIcon: IconButton(
                      tooltip: _obscurePassword
                          ? 'Show password'
                          : 'Hide password',
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                if (_isSignUp) ...[
                  const SizedBox(height: 14),
                  TextField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirmPassword,
                    enabled: !_submitting,
                    textInputAction: TextInputAction.done,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.ink,
                    ),
                    onChanged: (_) {
                      if (_errorMessage != null) {
                        setState(() => _errorMessage = null);
                      }
                    },
                    onSubmitted: (_) => _submit(),
                    decoration: _fieldDecoration(
                      label: 'Confirm Password',
                      prefixIcon: Icons.lock_outline,
                      suffixIcon: IconButton(
                        tooltip: _obscureConfirmPassword
                            ? 'Show password'
                            : 'Hide password',
                        onPressed: () {
                          setState(
                            () => _obscureConfirmPassword =
                                !_obscureConfirmPassword,
                          );
                        },
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
                if (_errorMessage != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDECEB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFF3B8B4),
                      ),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton(
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.onAccent,
                            ),
                          )
                        : Text(
                            _isSignUp ? 'Sign Up' : 'Sign In',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _isSignUp
                          ? 'Already have an account?'
                          : 'Don\'t have an account?',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    TextButton(
                      onPressed: _submitting ? null : _toggleMode,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.accentInk,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        _isSignUp ? 'Sign in' : 'Sign up',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TopHeaderBar extends StatefulWidget {
  final VoidCallback onLogoTap;
  final String signedInUser;
  final VoidCallback onSignOutTap;

  const TopHeaderBar({
    super.key,
    required this.onLogoTap,
    required this.signedInUser,
    required this.onSignOutTap,
  });

  @override
  State<TopHeaderBar> createState() => _TopHeaderBarState();
}

class _TopHeaderBarState extends State<TopHeaderBar> {
  bool _logoHovered = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _logoHovered = true),
            onExit: (_) => setState(() => _logoHovered = false),
            child: GestureDetector(
              onTap: widget.onLogoTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                decoration: BoxDecoration(
                  color: _logoHovered
                      ? AppColors.accentMuted
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _logoHovered
                        ? AppColors.accentBorder
                        : Colors.transparent,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: _logoHovered
                            ? AppColors.accentHover
                            : AppColors.accent,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.accentBorder),
                      ),
                      child: const Icon(
                        Icons.bolt,
                        size: 14,
                        color: AppColors.onAccent,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'FlashExtract',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        letterSpacing: -0.2,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Spacer(),
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.accentMuted,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accentBorder),
            ),
            child: Text(
              widget.signedInUser.isEmpty
                  ? ''
                  : widget.signedInUser[0].toUpperCase(),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            widget.signedInUser,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 14),
          MatteToggleButton(
            label: 'SIGN OUT',
            onTap: widget.onSignOutTap,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            borderRadius: 10,
            fontSize: 11,
          ),
        ],
      ),
    );
  }
}

class MainHomeBody extends StatelessWidget {
  final VoidCallback onUploadTap;
  final bool isUploading;
  final double uploadProgress;
  final String uploadStatus;

  const MainHomeBody({
    super.key,
    required this.onUploadTap,
    this.isUploading = false,
    this.uploadProgress = 0.0,
    this.uploadStatus = '',
  });

  static const String tagline = 'Extract what matters. Remember it longer.';

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.accentMuted,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.accentBorder),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bolt, size: 14, color: AppColors.accentInk),
                  SizedBox(width: 4),
                  Text(
                    'AI FLASHCARD WORKSPACE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: AppColors.accentInk,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'FlashExtract',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.8,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              tagline,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 28),
            MatteToggleButton(
              label: isUploading ? 'Uploading...' : 'Upload File',
              icon: isUploading ? Icons.sync : Icons.upload_outlined,
              isPrimary: true,
              onTap: isUploading ? null : onUploadTap,
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15),
              borderRadius: 12,
              fontSize: 14,
              letterSpacing: 0.2,
            ),
            if (isUploading) ...[
              const SizedBox(height: 22),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.accentBorder),
                  ),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(
                      begin: 0,
                      end: uploadProgress.clamp(0.0, 1.0),
                    ),
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  uploadStatus.isEmpty
                                      ? 'Uploading file...'
                                      : uploadStatus,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${(value * 100).round()}%',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accentInk,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: value,
                              minHeight: 6,
                              backgroundColor: AppColors.surfaceAlt,
                              color: AppColors.accent,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ] else ...[
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 360),
                child: const Text(
                  'Upload a PDF to generate flashcards and organize them into a deck',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class LearningProgressPanel extends StatelessWidget {
  final String folderName;
  final int totalCardCount;
  final double progressPercent;
  final String primaryLabel;
  final VoidCallback onPrimaryTap;

  const LearningProgressPanel({
    super.key,
    required this.folderName,
    required this.totalCardCount,
    required this.progressPercent,
    required this.primaryLabel,
    required this.onPrimaryTap,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = (progressPercent / 100).clamp(0.0, 1.0).toDouble();
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Learning Progress',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$totalCardCount cards in deck  •  $folderName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 44,
                height: 44,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: clamped,
                        strokeWidth: 3.0,
                        backgroundColor: AppColors.surfaceAlt,
                        color: AppColors.accent,
                      ),
                    ),
                    Text(
                      '${progressPercent.round()}%',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: clamped,
              minHeight: 5,
              backgroundColor: AppColors.surfaceAlt,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: MatteToggleButton(
              label: primaryLabel,
              onTap: onPrimaryTap,
              padding: const EdgeInsets.symmetric(vertical: 11),
              borderRadius: 12,
              fontSize: 13,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class FolderContentBody extends StatelessWidget {
  final StudyFolder folder;
  final int totalCardCount;
  final double progressPercent;

  final List<Flashcard> cards;
  final String? activeCardId;
  final VoidCallback onViewAllTap;
  final ValueChanged<String> onSelectCard;
  final ValueChanged<String> onCardToggleMastered;

  const FolderContentBody({
    super.key,
    required this.folder,
    required this.totalCardCount,
    required this.progressPercent,
    required this.cards,
    required this.activeCardId,
    required this.onViewAllTap,
    required this.onSelectCard,
    required this.onCardToggleMastered,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
          child: LearningProgressPanel(
            folderName: folder.name,
            totalCardCount: totalCardCount,
            progressPercent: progressPercent,
            primaryLabel: 'View All',
            onPrimaryTap: onViewAllTap,
          ),
        ),
        Expanded(
          child: FlashcardCarousel(
            key: ValueKey(cards.map((c) => c.id).join(',')),
            cards: cards,
            activeCardId: activeCardId,
            onSelectCard: onSelectCard,
            onCardToggleMastered: onCardToggleMastered,
          ),
        ),
      ],
    );
  }
}

class FlashcardCarousel extends StatefulWidget {
  final List<Flashcard> cards;
  final String? activeCardId;
  final ValueChanged<String> onSelectCard;
  final ValueChanged<String> onCardToggleMastered;

  const FlashcardCarousel({
    super.key,
    required this.cards,
    required this.activeCardId,
    required this.onSelectCard,
    required this.onCardToggleMastered,
  });

  @override
  State<FlashcardCarousel> createState() => _FlashcardCarouselState();
}

class _FlashcardCarouselState extends State<FlashcardCarousel> {
  static const double _viewportFraction = 0.66;
  static const Duration _slideDuration = Duration(milliseconds: 420);

  late final PageController _controller;
  bool _animating = false;
  int _animationToken = 0;

  int _indexOfActive() {
    final i = widget.cards.indexWhere((c) => c.id == widget.activeCardId);
    return i < 0 ? 0 : i;
  }

  @override
  void initState() {
    super.initState();
    _controller = PageController(
      initialPage: _indexOfActive(),
      viewportFraction: _viewportFraction,
    );
  }

  @override
  void didUpdateWidget(covariant FlashcardCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.cards.isEmpty ||
        !_controller.hasClients ||
        !_controller.position.haveDimensions) {
      return;
    }
    final target = _indexOfActive();
    final current = (_controller.page ?? target.toDouble()).round();
    if (target != current) _slideTo(target);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _slideTo(int index) async {
    final token = ++_animationToken;
    _animating = true;
    try {
      await _controller.animateToPage(
        index,
        duration: _slideDuration,
        curve: Curves.easeInOutCubic,
      );
    } finally {
      if (token == _animationToken) _animating = false;
    }
  }

  void _step(int delta) {
    final target = (_indexOfActive() + delta)
        .clamp(0, widget.cards.length - 1)
        .toInt();
    if (target != _indexOfActive()) {
      widget.onSelectCard(widget.cards[target].id);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cards.isEmpty) {
      return const Center(
        child: Text(
          'No cards in this deck yet.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _step(-1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _step(1),
      },
      child: Focus(
        autofocus: true,
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            dragDevices: {
              PointerDeviceKind.touch,
              PointerDeviceKind.mouse,
              PointerDeviceKind.trackpad,
            },
          ),
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.cards.length,
            onPageChanged: (i) {
              if (_animating) return;
              widget.onSelectCard(widget.cards[i].id);
            },
            itemBuilder: (context, index) {
              final card = widget.cards[index];
              return _CarouselPage(
                controller: _controller,
                index: index,
                total: widget.cards.length,
                card: card,
                onSelect: () => widget.onSelectCard(card.id),
                onToggleMastered: () => widget.onCardToggleMastered(card.id),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CarouselPage extends StatefulWidget {
  final PageController controller;
  final int index;
  final int total;
  final Flashcard card;
  final VoidCallback onSelect;
  final VoidCallback onToggleMastered;

  const _CarouselPage({
    required this.controller,
    required this.index,
    required this.total,
    required this.card,
    required this.onSelect,
    required this.onToggleMastered,
  });

  @override
  State<_CarouselPage> createState() => _CarouselPageState();
}

class _CarouselPageState extends State<_CarouselPage> {
  bool _showAnswer = false;
  bool _cardHovered = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      child: _buildCard(),
      builder: (context, child) {
        var page = widget.controller.initialPage.toDouble();
        if (widget.controller.hasClients &&
            widget.controller.position.haveDimensions) {
          page = widget.controller.page ?? page;
        }
        final distance = (page - widget.index).abs().clamp(0.0, 1.0).toDouble();
        final isCurrent = distance < 0.5;

        return LayoutBuilder(
          builder: (context, constraints) {
            final inset = constraints.maxHeight * 0.04 * distance;
            return Padding(
              padding: EdgeInsets.fromLTRB(22, 14 + inset, 22, 14 + inset),
              child: Opacity(
                opacity: 1.0 - 0.45 * distance,
                child: isCurrent
                    ? child
                    : GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: widget.onSelect,
                        child: AbsorbPointer(child: child),
                      ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCard() {
    final card = widget.card;
    return MouseRegion(
      onEnter: (_) => setState(() => _cardHovered = true),
      onExit: (_) => setState(() => _cardHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _showAnswer
              ? AppColors.accentMuted
              : _cardHovered
                  ? AppColors.surfaceHighlight
                  : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: (_showAnswer || _cardHovered)
                ? AppColors.accentBorder
                : AppColors.borderStrong,
            width: (_showAnswer || _cardHovered) ? 1.4 : 1.0,
          ),
          boxShadow: _cardHovered
              ? [
                  BoxShadow(
                    color: AppColors.accentBorder.withValues(alpha: 0.14),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ]
              : const [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _showAnswer
                        ? AppColors.accent
                        : AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _showAnswer
                          ? AppColors.accentBorder
                          : AppColors.borderStrong,
                    ),
                  ),
                  child: Text(
                    _showAnswer ? 'ANSWER' : 'QUESTION',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: _showAnswer
                          ? AppColors.onAccent
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '${widget.index + 1} / ${widget.total}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _showAnswer = !_showAnswer),
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      transitionBuilder: (child, animation) {
                        final turn =
                            Tween(begin: 0.5, end: 1.0).animate(animation);
                        return ScaleTransition(scale: turn, child: child);
                      },
                      child: _showAnswer
                          ? SingleChildScrollView(
                              key: const ValueKey('answer'),
                              child: Text(
                                card.answer,
                                style: const TextStyle(
                                  fontSize: 18,
                                  height: 1.55,
                                  color: AppColors.ink,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            )
                          : Text(
                              card.question,
                              key: const ValueKey('question'),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.3,
                                height: 1.3,
                                color: AppColors.ink,
                              ),
                              textAlign: TextAlign.center,
                            ),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _showAnswer
                      ? 'Click card to show question'
                      : 'Click card to flip',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                  ),
                ),
                const Spacer(),
                _MasteryToggleButton(
                  isMastered: card.isMastered,
                  onTap: widget.onToggleMastered,
                  size: 60,
                  iconSize: 30,
                  borderRadius: 16,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MasteryToggleButton extends StatefulWidget {
  final bool isMastered;
  final VoidCallback onTap;
  final double size;
  final double iconSize;
  final double borderRadius;

  const _MasteryToggleButton({
    required this.isMastered,
    required this.onTap,
    required this.size,
    required this.iconSize,
    required this.borderRadius,
  });

  @override
  State<_MasteryToggleButton> createState() => _MasteryToggleButtonState();
}

class _MasteryToggleButtonState extends State<_MasteryToggleButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.isMastered
        ? (_pressed
              ? AppColors.accentPressed
              : _hovered
                  ? AppColors.accentHover
                  : AppColors.accent)
        : (_pressed
              ? AppColors.accentMuted
              : _hovered
                  ? AppColors.surfaceHighlight
                  : AppColors.surfaceAlt);

    final fg = widget.isMastered
        ? AppColors.onAccent
        : (_hovered ? AppColors.ink : AppColors.textSecondary);

    final border = widget.isMastered
        ? AppColors.accentBorder
        : (_hovered ? AppColors.accentBorder : AppColors.borderStrong);

    return Tooltip(
      message: widget.isMastered ? 'Marked mastered' : 'Mark as mastered',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() {
          _hovered = false;
          _pressed = false;
        }),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOutCubic,
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(widget.borderRadius),
              border: Border.all(color: border, width: 1.4),
              boxShadow: (_hovered || widget.isMastered)
                  ? [
                      BoxShadow(
                        color: AppColors.accentBorder.withValues(
                          alpha: widget.isMastered ? 0.24 : 0.14,
                        ),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : const [],
            ),
            child: Icon(Icons.check_rounded, size: widget.iconSize, color: fg),
          ),
        ),
      ),
    );
  }
}

class FolderTileViewBody extends StatelessWidget {
  final StudyFolder folder;
  final int totalCardCount;
  final List<Flashcard> cards;
  final double progressPercent;
  final Set<String> revealedCardIds;
  final VoidCallback onBackToSingleView;
  final ValueChanged<String> onToggleSingleCardAnswer;
  final ValueChanged<Flashcard> onEditCard;
  final ValueChanged<String> onDeleteCard;
  final ValueChanged<String> onCardToggleMastered;

  const FolderTileViewBody({
    super.key,
    required this.folder,
    required this.totalCardCount,
    required this.cards,
    required this.progressPercent,
    required this.revealedCardIds,
    required this.onBackToSingleView,
    required this.onToggleSingleCardAnswer,
    required this.onEditCard,
    required this.onDeleteCard,
    required this.onCardToggleMastered,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LearningProgressPanel(
            folderName: folder.name,
            totalCardCount: totalCardCount,
            progressPercent: progressPercent,
            primaryLabel: 'Start Practice',
            onPrimaryTap: onBackToSingleView,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.borderStrong),
                ),
                child: Text(
                  'All cards (${cards.length})',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cards.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 24,
              mainAxisSpacing: 20,
              childAspectRatio: 2.1,
            ),
            itemBuilder: (context, index) {
              final card = cards[index];
              final isRevealed = revealedCardIds.contains(card.id);

              return TileFlashcard(
                indexNumber: index + 1,
                card: card,
                isAnswerVisible: isRevealed,
                showNumberBadge: false,
                onToggleAnswer: () => onToggleSingleCardAnswer(card.id),
                onEdit: () => onEditCard(card),
                onDelete: () => onDeleteCard(card.id),
                onToggleMastered: () => onCardToggleMastered(card.id),
              );
            },
          ),
        ],
      ),
    );
  }
}

class TileFlashcard extends StatefulWidget {
  final int indexNumber;
  final Flashcard card;
  final bool isAnswerVisible;
  final bool showNumberBadge;
  final VoidCallback onToggleAnswer;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleMastered;

  const TileFlashcard({
    super.key,
    required this.indexNumber,
    required this.card,
    required this.isAnswerVisible,
    required this.showNumberBadge,
    required this.onToggleAnswer,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleMastered,
  });

  @override
  State<TileFlashcard> createState() => _TileFlashcardState();
}

class _TileFlashcardState extends State<TileFlashcard> {
  static const Duration _duration = Duration(milliseconds: 280);
  static const double _overlap = 18;

  bool _frontHovered = false;
  bool _answerHovered = false;

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final isAnswerVisible = widget.isAnswerVisible;

    return LayoutBuilder(
      builder: (context, constraints) {
        final frontWidth =
            constraints.maxWidth * (isAnswerVisible ? 0.56 : 0.68);

        return Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedPositioned(
              duration: _duration,
              curve: Curves.easeOutCubic,
              left: frontWidth - _overlap,
              right: 0,
              top: 6,
              bottom: 0,
              child: Transform.rotate(
                angle: 0.014,
                child: AnimatedOpacity(
                  duration: _duration,
                  opacity: (isAnswerVisible || _answerHovered) ? 1.0 : 0.85,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    onEnter: (_) => setState(() => _answerHovered = true),
                    onExit: (_) => setState(() => _answerHovered = false),
                    child: GestureDetector(
                      onTap: widget.onToggleAnswer,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.fromLTRB(
                          _overlap + 12,
                          10,
                          12,
                          10,
                        ),
                        decoration: BoxDecoration(
                          color: isAnswerVisible
                              ? AppColors.accentMuted
                              : _answerHovered
                                  ? AppColors.surfaceHighlight
                                  : AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: (isAnswerVisible || _answerHovered)
                                ? AppColors.accentBorder
                                : AppColors.border,
                            width: (isAnswerVisible || _answerHovered)
                                ? 1.25
                                : 1.0,
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                if (widget.showNumberBadge)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.accent,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${widget.indexNumber}',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.onAccent,
                                      ),
                                    ),
                                  ),
                                const Spacer(),
                                Text(
                                  'Answer',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isAnswerVisible
                                        ? AppColors.accentInk
                                        : AppColors.textTertiary,
                                  ),
                                ),
                              ],
                            ),
                            Expanded(
                              child: Center(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  child: isAnswerVisible
                                      ? Text(
                                          card.answer,
                                          key: const ValueKey('answer'),
                                          maxLines: 5,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            height: 1.4,
                                            color: AppColors.ink,
                                          ),
                                        )
                                      : Icon(
                                          Icons.visibility_off_outlined,
                                          key: const ValueKey('hidden'),
                                          size: 24,
                                          color: _answerHovered
                                              ? AppColors.ink
                                              : AppColors.textTertiary,
                                        ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            AnimatedPositioned(
              duration: _duration,
              curve: Curves.easeOutCubic,
              left: 0,
              top: 0,
              bottom: 10,
              width: frontWidth,
              child: MouseRegion(
                onEnter: (_) => setState(() => _frontHovered = true),
                onExit: (_) => setState(() => _frontHovered = false),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  transform: Matrix4.translationValues(
                    0,
                    _frontHovered ? -2.0 : 0.0,
                    0,
                  ),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _frontHovered
                        ? AppColors.surfaceHighlight
                        : AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _frontHovered
                          ? AppColors.accentBorder
                          : AppColors.borderStrong,
                      width: _frontHovered ? 1.3 : 1.0,
                    ),
                    boxShadow: _frontHovered
                        ? [
                            BoxShadow(
                              color: AppColors.accentBorder.withValues(alpha: 0.14),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : const [],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Spacer(),
                          MatteIconAction(
                            icon: Icons.edit_outlined,
                            tooltip: 'Edit card',
                            onTap: widget.onEdit,
                          ),
                          const SizedBox(width: 4),
                          MatteIconAction(
                            icon: Icons.delete_outline,
                            tooltip: 'Delete card',
                            hoverColor: AppColors.error,
                            onTap: widget.onDelete,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                card.question,
                                maxLines: 5,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  height: 1.35,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: _MasteryToggleButton(
                                isMastered: card.isMastered,
                                onTap: widget.onToggleMastered,
                                size: 46,
                                iconSize: 24,
                                borderRadius: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}