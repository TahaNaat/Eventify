import 'dart:io';
import 'package:flutter/material.dart';
import '../backend/services/image_service.dart';
import '../theme/app_theme.dart';
import '../utils/avatar_utils.dart';

class ImagePickerWidget extends StatefulWidget {
  final String? currentImagePath;
  final String label;
  final double? width;
  final double? height;
  final Function(String?) onImageSelected;
  final bool isRequired;

  const ImagePickerWidget({
    super.key,
    this.currentImagePath,
    required this.label,
    this.width,
    this.height,
    required this.onImageSelected,
    this.isRequired = false,
  });

  @override
  State<ImagePickerWidget> createState() => _ImagePickerWidgetState();
}

class _ImagePickerWidgetState extends State<ImagePickerWidget> {
  final ImageService _imageService = ImageService();
  String? _selectedImagePath;

  @override
  void initState() {
    super.initState();
    // Get safe avatar URL to avoid SVG decode errors
    _selectedImagePath =
        AvatarUtils.getSafeAvatarUrl(widget.currentImagePath, 'user');
    print(
        'Debug: ImagePickerWidget initState - currentImagePath: ${widget.currentImagePath}');
    print(
        'Debug: ImagePickerWidget initState - _selectedImagePath: $_selectedImagePath');
  }

  Future<void> _pickImage() async {
    try {
      File? imageFile;

      // Try the dialog method first
      try {
        imageFile = await _imageService.pickImage(context);
      } catch (e) {
        print('Dialog method failed, trying direct method: $e');
        // Fallback to direct method
        imageFile = await _imageService.pickImageDirectly();
      }

      if (imageFile != null) {
        // Save image to app directory
        final String? savedPath = await _imageService.saveImageToAppDirectory(
          imageFile,
          widget.label.toLowerCase().replaceAll(' ', '_'),
        );

        if (savedPath != null) {
          print('Debug: Image saved successfully to: $savedPath');
          setState(() {
            _selectedImagePath = savedPath;
          });
          widget.onImageSelected(savedPath);
        } else {
          print('Debug: Failed to save image');
          _showErrorSnackBar('Failed to save image');
        }
      }
    } catch (e) {
      print('Error picking image: $e');
      // Show fallback option
      _showFallbackDialog();
    }
  }

  void _showFallbackDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Image Picker Issue'),
        content: const Text(
          'The image picker is having issues. You can use the URL input method instead.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImagePath = null;
    });
    widget.onImageSelected(null);
  }

  void _showUrlInputDialog() {
    final TextEditingController urlController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Image URL'),
        content: TextField(
          controller: urlController,
          decoration: const InputDecoration(
            labelText: 'Image URL',
            hintText: 'https://example.com/image.jpg',
            prefixIcon: Icon(Icons.link),
          ),
          keyboardType: TextInputType.url,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final url = urlController.text.trim();
              if (url.isNotEmpty) {
                print('Debug: URL image selected: $url');
                setState(() {
                  _selectedImagePath = url;
                });
                widget.onImageSelected(url);
                Navigator.of(context).pop();
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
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
          Text(
            ' *',
            style: TextStyle(color: Colors.red),
          ),
        const SizedBox(height: 8),

        // Image display and picker
        GestureDetector(
          onTap: _pickImage,
          child: Container(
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
                        child: _imageService.getImageWidget(
                          _selectedImagePath,
                          width: widget.width ?? double.infinity,
                          height: widget.height ?? 200,
                          fit: BoxFit.cover,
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
                        'Tap to add ${widget.label.toLowerCase()}',
                        style: AppTheme.bodyMedium.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
          ),
        ),

        const SizedBox(height: 8),

        // Action buttons
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo_library, size: 16),
                label: const Text('Choose Image'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.violetPrimary,
                  side: BorderSide(color: AppTheme.violetPrimary),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _showUrlInputDialog,
                icon: const Icon(Icons.link, size: 16),
                label: const Text('Add URL'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.violetPrimary,
                  side: BorderSide(color: AppTheme.violetPrimary),
                ),
              ),
            ),
          ],
        ),

        if (_selectedImagePath != null) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _removeImage,
              icon: const Icon(Icons.delete, size: 16),
              label: const Text('Remove Image'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
