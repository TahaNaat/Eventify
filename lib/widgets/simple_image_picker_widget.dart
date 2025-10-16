import 'dart:io';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SimpleImagePickerWidget extends StatefulWidget {
  final String? currentImagePath;
  final String label;
  final double? width;
  final double? height;
  final Function(String?) onImageSelected;
  final bool isRequired;

  const SimpleImagePickerWidget({
    super.key,
    this.currentImagePath,
    required this.label,
    this.width,
    this.height,
    required this.onImageSelected,
    this.isRequired = false,
  });

  @override
  State<SimpleImagePickerWidget> createState() =>
      _SimpleImagePickerWidgetState();
}

class _SimpleImagePickerWidgetState extends State<SimpleImagePickerWidget> {
  final TextEditingController _urlController = TextEditingController();
  String? _selectedImagePath;
  bool _showUrlInput = false;

  @override
  void initState() {
    super.initState();
    _selectedImagePath = widget.currentImagePath;
    if (_selectedImagePath != null && _selectedImagePath!.startsWith('http')) {
      _urlController.text = _selectedImagePath!;
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _setImageFromUrl() {
    final url = _urlController.text.trim();
    if (url.isNotEmpty) {
      setState(() {
        _selectedImagePath = url;
        _showUrlInput = false;
      });
      widget.onImageSelected(url);
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImagePath = null;
      _urlController.clear();
    });
    widget.onImageSelected(null);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTheme.bodyLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        if (widget.isRequired)
          const Text(
            ' *',
            style: TextStyle(color: Colors.red),
          ),
        const SizedBox(height: 8),

        // Image display
        Container(
          width: widget.width ?? double.infinity,
          height: widget.height ?? 200,
          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.grey[300]!,
              width: 2,
              style: BorderStyle.solid,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: _selectedImagePath != null
              ? Stack(
                  children: [
                    // Display selected image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: _selectedImagePath!.startsWith('http')
                          ? Image.network(
                              _selectedImagePath!,
                              width: widget.width ?? double.infinity,
                              height: widget.height ?? 200,
                              fit: BoxFit.cover,
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Container(
                                  width: widget.width ?? double.infinity,
                                  height: widget.height ?? 200,
                                  color: AppTheme.violet50,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      value:
                                          loadingProgress.expectedTotalBytes !=
                                                  null
                                              ? loadingProgress
                                                      .cumulativeBytesLoaded /
                                                  loadingProgress
                                                      .expectedTotalBytes!
                                              : null,
                                      color: AppTheme.violetPrimary,
                                    ),
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return _buildErrorWidget();
                              },
                            )
                          : Image.file(
                              File(_selectedImagePath!),
                              width: widget.width ?? double.infinity,
                              height: widget.height ?? 200,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return _buildErrorWidget();
                              },
                            ),
                    ),

                    // Remove button
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: _removeImage,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add ${widget.label.toLowerCase()}',
                      style: AppTheme.bodyMedium.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
        ),

        const SizedBox(height: 8),

        // URL Input
        if (_showUrlInput) ...[
          TextField(
            controller: _urlController,
            decoration: InputDecoration(
              labelText: 'Image URL',
              hintText: 'https://example.com/image.jpg',
              prefixIcon: const Icon(Icons.link),
              suffixIcon: IconButton(
                icon: const Icon(Icons.check),
                onPressed: _setImageFromUrl,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            keyboardType: TextInputType.url,
          ),
          const SizedBox(height: 8),
        ],

        // Action buttons
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _showUrlInput = !_showUrlInput;
                  });
                },
                icon: Icon(_showUrlInput ? Icons.close : Icons.link, size: 16),
                label: Text(_showUrlInput ? 'Cancel URL' : 'Add URL'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.violetPrimary,
                  side: BorderSide(color: AppTheme.violetPrimary),
                ),
              ),
            ),
            if (_selectedImagePath != null) ...[
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _removeImage,
                  icon: const Icon(Icons.delete, size: 16),
                  label: const Text('Remove'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      width: widget.width ?? double.infinity,
      height: widget.height ?? 200,
      decoration: BoxDecoration(
        color: AppTheme.violet100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.broken_image,
              color: AppTheme.violetPrimary,
              size: 48,
            ),
            const SizedBox(height: 8),
            Text(
              'Failed to load image',
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.violetPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


