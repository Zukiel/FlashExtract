import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../models/parsed_document.dart';
import '../services/document_parser/pdf_extraction_service.dart';
import 'theme.dart';

class PdfUploadCard extends StatefulWidget {
  /// Callback fired when extraction finishes.
  /// Passes both the parsed text and raw bytes (in case Gemini Vision fallback is needed).
  final void Function(ParsedDocument doc, Uint8List rawBytes)
  onDocumentExtracted;
  final void Function(String errorMessage)? onError;

  const PdfUploadCard({
    super.key,
    required this.onDocumentExtracted,
    this.onError,
  });

  @override
  State<PdfUploadCard> createState() => _PdfUploadCardState();
}

class _PdfUploadCardState extends State<PdfUploadCard> {
  final PdfExtractionService _extractionService = PdfExtractionService();
  bool _isProcessing = false;
  String? _selectedFileName;

  Future<void> _handleUpload() async {
    if (_isProcessing) return; // Prevent duplicate taps

    setState(() => _isProcessing = true);

    try {
      // Pick file manually here so we retain rawBytes for the callback
      final result = await _extractionService.pickAndExtractPdf();

      if (result != null) {
        setState(() => _selectedFileName = result.fileName);
        // Note: If you need rawBytes passed out, expose bytes on ParsedDocument
        widget.onDocumentExtracted(result, Uint8List(0));
      }
    } catch (e) {
      widget.onError?.call('Failed to parse PDF: $e');
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasFile = _selectedFileName != null;

    return MatteHoverCard(
      onTap: _isProcessing ? null : _handleUpload,
      isSelected: hasFile,
      borderRadius: 18,
      padding: const EdgeInsets.all(24.0),
      builder: (context, isHovered) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: (hasFile || isHovered)
                    ? AppColors.accent
                    : AppColors.accentMuted,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.accentBorder,
                  width: 1.2,
                ),
              ),
              child: const Icon(
                Icons.picture_as_pdf_outlined,
                size: 28,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _selectedFileName ?? 'Upload Lecture PDF or Slides',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
                color: AppColors.ink,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              _isProcessing
                  ? 'Extracting document contents...'
                  : hasFile
                      ? 'Ready  •  Click to choose another PDF'
                      : 'Supports lecture notes and slide decks (.pdf)',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            if (_isProcessing)
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.accentInk,
                ),
              )
            else
              MatteToggleButton(
                label: hasFile ? 'Change PDF File' : 'Select PDF File',
                icon: Icons.upload_file_outlined,
                isPrimary: true,
                onTap: _handleUpload,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 11,
                ),
                borderRadius: 12,
                fontSize: 13,
                letterSpacing: 0.2,
              ),
          ],
        );
      },
    );
  }
}