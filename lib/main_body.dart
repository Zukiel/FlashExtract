import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;

import 'folders_and_flashcards.dart';
import 'theme.dart';

class TopHeaderBar extends StatelessWidget {
  final String selectedLang;
  final VoidCallback onLogoTap;
  final ValueChanged<String?> onLangChanged;
  final VoidCallback onSignUpTap;

  final String? signedInUser;
  final VoidCallback? onSignOutTap;

  const TopHeaderBar({
    required this.selectedLang,
    required this.onLogoTap,
    required this.onLangChanged,
    required this.onSignUpTap,
    this.signedInUser,
    this.onSignOutTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: onLogoTap,
            borderRadius: BorderRadius.circular(8),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 6, horizontal: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bolt, size: 20, color: AppColors.ink),
                  SizedBox(width: 6),
                  Text(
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
          const Spacer(),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedLang,
              isDense: true,
              icon: const Icon(Icons.keyboard_arrow_down, size: 18),
              iconEnabledColor: AppColors.textSecondary,
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(12),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
              items: const ['EN', 'ES', 'FIL']
                  .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                  .toList(),
              onChanged: onLangChanged,
            ),
          ),
          const SizedBox(width: 16),
          if (signedInUser == null)
            ElevatedButton(
              onPressed: onSignUpTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: Colors.white,
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'SIGN UP',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                ),
              ),
            )
          else ...[
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.surfaceAlt,
                shape: BoxShape.circle,
              ),
              child: Text(
                signedInUser!.isEmpty ? '' : signedInUser![0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              signedInUser!,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 14),
            OutlinedButton(
              onPressed: onSignOutTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.ink,
                side: const BorderSide(color: AppColors.border),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'SIGN OUT',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class MainHomeBody extends StatelessWidget {
  final VoidCallback onDropOrUploadTap;

  const MainHomeBody({required this.onDropOrUploadTap});

  static const String tagline = 'Extract what matters. Remember it longer.';

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'FlashExtract',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.8,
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
            const SizedBox(height: 32),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: SizedBox(
                height: 150,
                width: double.infinity,
                child: InkWell(
                  onTap: onDropOrUploadTap,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Drop a file or ',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'upload',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Icon(Icons.upload_outlined,
                                      size: 14, color: AppColors.ink),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'Generated flashcards appear under their source filename in the sidebar',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

BoxDecoration _whiteCardDecoration({double radius = 12}) {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: AppColors.border),
  );
}

class LearningProgressPanel extends StatelessWidget {
  final String folderName;
  final int totalCardCount;
  final double progressPercent;
  final CardDifficulty activeFilter;
  final String primaryLabel;
  final VoidCallback onPrimaryTap;
  final VoidCallback onSaveProgressTap;
  final VoidCallback onResetTap;
  final VoidCallback onBlueFilterTap;
  final VoidCallback onPinkFilterTap;

  const LearningProgressPanel({
    super.key,
    required this.folderName,
    required this.totalCardCount,
    required this.progressPercent,
    required this.activeFilter,
    required this.primaryLabel,
    required this.onPrimaryTap,
    required this.onSaveProgressTap,
    required this.onResetTap,
    required this.onBlueFilterTap,
    required this.onPinkFilterTap,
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
              IconButton(
                tooltip: 'Reset progress',
                onPressed: onResetTap,
                icon: const Icon(Icons.restart_alt,
                    size: 18, color: AppColors.textTertiary),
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
                        strokeWidth: 2.5,
                        backgroundColor: AppColors.border,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      '${progressPercent.round()}%',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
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
              minHeight: 4,
              backgroundColor: AppColors.border,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 96,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 190,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _PanelButton(
                          label: primaryLabel,
                          onTap: onPrimaryTap,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: _PanelButton(
                          label: 'Save Progress',
                          onTap: onSaveProgressTap,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _FilterBox(
                    label: 'Easy',
                    tint: AppColors.easyTint,
                    accent: AppColors.easy,
                    isSelected: activeFilter == CardDifficulty.blue,
                    onTap: onBlueFilterTap,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _FilterBox(
                    label: 'Hard',
                    tint: AppColors.hardTint,
                    accent: AppColors.hard,
                    isSelected: activeFilter == CardDifficulty.pink,
                    onTap: onPinkFilterTap,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PanelButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PanelButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        elevation: 0,
        padding: EdgeInsets.zero,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
    );
  }
}

class _FilterBox extends StatelessWidget {
  final String label;
  final Color tint;
  final Color accent;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterBox({
    required this.label,
    required this.tint,
    required this.accent,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tint,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? accent : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
            color: accent,
          ),
        ),
      ),
    );
  }
}

class _DifficultyPill extends StatelessWidget {
  final String label;
  final Color tint;
  final Color accent;
  final bool isSelected;
  final VoidCallback onTap;

  const _DifficultyPill({
    required this.label,
    required this.tint,
    required this.accent,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 76,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tint,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? accent : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: accent,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class FolderContentBody extends StatelessWidget {
  final StudyFolder folder;
  final int totalCardCount;
  final double progressPercent;
  final CardDifficulty activeFilter;

  final List<FlashcardItem> cards;
  final String? activeCardId;
  final bool showExportedOwnerDifficulties;
  final VoidCallback onToggleExportedOwnerDifficulties;
  final VoidCallback onViewAllTap;
  final VoidCallback onSaveProgressTap;
  final VoidCallback onResetTap;
  final VoidCallback onBlueFilterTap;
  final VoidCallback onPinkFilterTap;
  final ValueChanged<String> onSelectCard;
  final void Function(String cardId, CardDifficulty diff) onCardSetDifficulty;
  final ValueChanged<String> onCardToggleMastered;

  const FolderContentBody({
    super.key,
    required this.folder,
    required this.totalCardCount,
    required this.progressPercent,
    required this.activeFilter,
    required this.cards,
    required this.activeCardId,
    required this.showExportedOwnerDifficulties,
    required this.onToggleExportedOwnerDifficulties,
    required this.onViewAllTap,
    required this.onSaveProgressTap,
    required this.onResetTap,
    required this.onBlueFilterTap,
    required this.onPinkFilterTap,
    required this.onSelectCard,
    required this.onCardSetDifficulty,
    required this.onCardToggleMastered,
  });

  @override
  Widget build(BuildContext context) {
    final hasExportedFlags = cards.any((c) => c.exportedOwnerDifficult != null);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
          child: LearningProgressPanel(
            folderName: folder.name,
            totalCardCount: totalCardCount,
            progressPercent: progressPercent,
            activeFilter: activeFilter,
            primaryLabel: 'View All',
            onPrimaryTap: onViewAllTap,
            onSaveProgressTap: onSaveProgressTap,
            onResetTap: onResetTap,
            onBlueFilterTap: onBlueFilterTap,
            onPinkFilterTap: onPinkFilterTap,
          ),
        ),
        if (hasExportedFlags)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 15),
                const SizedBox(width: 6),
                const Text(
                  'Imported owner difficulty available',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Show Owner Hard',
                      style: TextStyle(fontSize: 11)),
                  selected: showExportedOwnerDifficulties,
                  onSelected: (_) => onToggleExportedOwnerDifficulties(),
                ),
              ],
            ),
          ),
        Expanded(
          child: FlashcardCarousel(
            key: ValueKey(cards.map((c) => c.id).join(',')),
            cards: cards,
            activeCardId: activeCardId,
            showExportedOwnerDifficulties: showExportedOwnerDifficulties,
            onSelectCard: onSelectCard,
            onCardSetDifficulty: onCardSetDifficulty,
            onCardToggleMastered: onCardToggleMastered,
          ),
        ),
      ],
    );
  }
}

class FlashcardCarousel extends StatefulWidget {
  final List<FlashcardItem> cards;
  final String? activeCardId;
  final bool showExportedOwnerDifficulties;
  final ValueChanged<String> onSelectCard;
  final void Function(String cardId, CardDifficulty diff) onCardSetDifficulty;
  final ValueChanged<String> onCardToggleMastered;

  const FlashcardCarousel({
    super.key,
    required this.cards,
    required this.activeCardId,
    required this.showExportedOwnerDifficulties,
    required this.onSelectCard,
    required this.onCardSetDifficulty,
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
    final target =
        (_indexOfActive() + delta).clamp(0, widget.cards.length - 1).toInt();
    if (target != _indexOfActive()) {
      widget.onSelectCard(widget.cards[target].id);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cards.isEmpty) {
      return const Center(child: Text('No cards match the current filter.'));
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
                showExportedOwnerDifficulties:
                    widget.showExportedOwnerDifficulties,
                onSelect: () => widget.onSelectCard(card.id),
                onSetDifficulty: (d) =>
                    widget.onCardSetDifficulty(card.id, d),
                onToggleMastered: () => widget.onCardToggleMastered(card.id),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CarouselPage extends StatelessWidget {
  final PageController controller;
  final int index;
  final int total;
  final FlashcardItem card;
  final bool showExportedOwnerDifficulties;
  final VoidCallback onSelect;
  final ValueChanged<CardDifficulty> onSetDifficulty;
  final VoidCallback onToggleMastered;

  const _CarouselPage({
    required this.controller,
    required this.index,
    required this.total,
    required this.card,
    required this.showExportedOwnerDifficulties,
    required this.onSelect,
    required this.onSetDifficulty,
    required this.onToggleMastered,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      child: _buildCard(),
      builder: (context, child) {
        var page = controller.initialPage.toDouble();
        if (controller.hasClients && controller.position.haveDimensions) {
          page = controller.page ?? page;
        }
        // 0 = this card is centred, 1 = a full page away.
        final distance = (page - index).abs().clamp(0.0, 1.0).toDouble();
        final isCurrent = distance < 0.5;

        return LayoutBuilder(
          builder: (context, constraints) {
            // Neighbours are a little shorter than the current card.
            final inset = constraints.maxHeight * 0.04 * distance;
            return Padding(
              padding: EdgeInsets.fromLTRB(22, 14 + inset, 22, 14 + inset),
              child: Opacity(
                opacity: 1.0 - 0.45 * distance,
                child: isCurrent
                    ? child
                    : GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onSelect,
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
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _whiteCardDecoration(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _DifficultyPill(
                label: 'Easy',
                tint: AppColors.easyTint,
                accent: AppColors.easy,
                isSelected: card.difficulty == CardDifficulty.blue,
                onTap: () => onSetDifficulty(CardDifficulty.blue),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${index + 1} / $total',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textTertiary,
                      ),
                    ),
                    if (showExportedOwnerDifficulties &&
                        card.exportedOwnerDifficult == true) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Owner: Hard',
                          style: TextStyle(
                            color: AppColors.ink,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              _DifficultyPill(
                label: 'Hard',
                tint: AppColors.hardTint,
                accent: AppColors.hard,
                isSelected: card.difficulty == CardDifficulty.pink,
                onTap: () => onSetDifficulty(CardDifficulty.pink),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.question,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.3,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    card.answer,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.55,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: TextButton.icon(
              onPressed: onToggleMastered,
              style: TextButton.styleFrom(
                foregroundColor: card.isMastered
                    ? AppColors.success
                    : AppColors.textSecondary,
              ),
              icon: Icon(
                card.isMastered
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                size: 16,
              ),
              label: Text(
                card.isMastered ? 'Mastered' : 'Mark Mastered',
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FolderTileViewBody extends StatelessWidget {
  final StudyFolder folder;
  final int totalCardCount;
  final List<FlashcardItem> cards;
  final double progressPercent;
  final CardDifficulty activeFilter;
  final bool showAllAnswersNumbered;
  final Set<String> revealedCardIds;
  final bool showExportedOwnerDifficulties;
  final VoidCallback onBackToSingleView;
  final VoidCallback onSaveProgressTap;
  final VoidCallback onResetTap;
  final VoidCallback onBlueFilterTap;
  final VoidCallback onPinkFilterTap;
  final VoidCallback onToggleSeeAllAnswers;
  final ValueChanged<String> onToggleSingleCardAnswer;
  final ValueChanged<FlashcardItem> onEditCard;
  final ValueChanged<String> onDeleteCard;
  final void Function(String cardId, CardDifficulty diff) onCardSetDifficulty;

  const FolderTileViewBody({
    super.key,
    required this.folder,
    required this.totalCardCount,
    required this.cards,
    required this.progressPercent,
    required this.activeFilter,
    required this.showAllAnswersNumbered,
    required this.revealedCardIds,
    required this.showExportedOwnerDifficulties,
    required this.onBackToSingleView,
    required this.onSaveProgressTap,
    required this.onResetTap,
    required this.onBlueFilterTap,
    required this.onPinkFilterTap,
    required this.onToggleSeeAllAnswers,
    required this.onToggleSingleCardAnswer,
    required this.onEditCard,
    required this.onDeleteCard,
    required this.onCardSetDifficulty,
  });

  String get _filterLabel {
    switch (activeFilter) {
      case CardDifficulty.blue:
        return 'Easy cards (${cards.length})';
      case CardDifficulty.pink:
        return 'Hard cards (${cards.length})';
      case CardDifficulty.none:
        return 'All cards (${cards.length})';
    }
  }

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
            activeFilter: activeFilter,
            primaryLabel: 'Start Practice',
            onPrimaryTap: onBackToSingleView,
            onSaveProgressTap: onSaveProgressTap,
            onResetTap: onResetTap,
            onBlueFilterTap: onBlueFilterTap,
            onPinkFilterTap: onPinkFilterTap,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  _filterLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: onToggleSeeAllAnswers,
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        showAllAnswersNumbered
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 16,
                        color: AppColors.ink,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        showAllAnswersNumbered ? 'Hide Answers' : 'See Answers',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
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
              final isRevealed =
                  showAllAnswersNumbered || revealedCardIds.contains(card.id);

              return TileFlashcard(
                indexNumber: index + 1,
                card: card,
                isAnswerVisible: isRevealed,
                showNumberBadge: showAllAnswersNumbered,
                showExportedOwnerDifficulties: showExportedOwnerDifficulties,
                onToggleAnswer: () => onToggleSingleCardAnswer(card.id),
                onEdit: () => onEditCard(card),
                onDelete: () => onDeleteCard(card.id),
                onSetDifficulty: (d) => onCardSetDifficulty(card.id, d),
              );
            },
          ),
        ],
      ),
    );
  }
}

class TileFlashcard extends StatelessWidget {
  final int indexNumber;
  final FlashcardItem card;
  final bool isAnswerVisible;
  final bool showNumberBadge;
  final bool showExportedOwnerDifficulties;
  final VoidCallback onToggleAnswer;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<CardDifficulty> onSetDifficulty;

  const TileFlashcard({
    super.key,
    required this.indexNumber,
    required this.card,
    required this.isAnswerVisible,
    required this.showNumberBadge,
    required this.showExportedOwnerDifficulties,
    required this.onToggleAnswer,
    required this.onEdit,
    required this.onDelete,
    required this.onSetDifficulty,
  });

  static const Duration _duration = Duration(milliseconds: 280);
  static const double _overlap = 18; // how far the answer tucks behind

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final frontWidth = constraints.maxWidth * (isAnswerVisible ? 0.56 : 0.68);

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
                  opacity: isAnswerVisible ? 1.0 : 0.6,
                  child: InkWell(
                    onTap: onToggleAnswer,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding:
                          const EdgeInsets.fromLTRB(_overlap + 12, 10, 12, 10),
                      decoration: _whiteCardDecoration(radius: 16)
                          .copyWith(color: AppColors.surface),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              if (showNumberBadge)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.ink,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '$indexNumber',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              const Spacer(),
                              const Text(
                                'Answer',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textTertiary,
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
                                    : const Icon(
                                        Icons.visibility_off_outlined,
                                        key: ValueKey('hidden'),
                                        size: 26,
                                        color: AppColors.textTertiary,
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
            AnimatedPositioned(
              duration: _duration,
              curve: Curves.easeOutCubic,
              left: 0,
              top: 0,
              bottom: 10,
              width: frontWidth,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: _whiteCardDecoration(radius: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        DifficultyDot(difficulty: card.difficulty),
                        const SizedBox(width: 6),
                        if (showExportedOwnerDifficulties &&
                            card.exportedOwnerDifficult == true)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceAlt,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Owner Hard',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                        const Spacer(),
                        InkWell(
                          onTap: onEdit,
                          child: const Icon(Icons.edit_outlined,
                              size: 17, color: AppColors.textSecondary),
                        ),
                        const SizedBox(width: 10),
                        InkWell(
                          onTap: onDelete,
                          child: const Icon(Icons.delete_outline,
                              size: 17, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Text(
                        card.question,
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}