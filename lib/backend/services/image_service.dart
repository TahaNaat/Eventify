import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class ImageService {
  static final ImageService _instance = ImageService._internal();
  factory ImageService() => _instance;
  ImageService._internal();

  final ImagePicker _picker = ImagePicker();

  // Pick image from gallery
  Future<File?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
        requestFullMetadata: false,
      );

      if (image != null) {
        final file = File(image.path);
        if (await file.exists()) {
          // Validate image format
          if (await _isValidImageFile(file)) {
            return file;
          } else {
            print('Selected file is not a valid image format: ${image.path}');
            return null;
          }
        } else {
          print('Selected image file does not exist: ${image.path}');
          return null;
        }
      }
      return null;
    } catch (e) {
      print('Error picking image from gallery: $e');
      return null;
    }
  }

  // Pick image from camera
  Future<File?> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
        requestFullMetadata: false,
      );

      if (image != null) {
        final file = File(image.path);
        if (await file.exists()) {
          // Validate image format
          if (await _isValidImageFile(file)) {
            return file;
          } else {
            print('Captured file is not a valid image format: ${image.path}');
            return null;
          }
        } else {
          print('Captured image file does not exist: ${image.path}');
          return null;
        }
      }
      return null;
    } catch (e) {
      print('Error picking image from camera: $e');
      return null;
    }
  }

  // Show image source selection dialog
  Future<File?> pickImage(BuildContext context) async {
    return await showModalBottomSheet<File?>(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () async {
                  Navigator.of(context).pop();
                  // Return the result directly
                  final result = await pickImageFromGallery();
                  if (context.mounted) {
                    Navigator.of(context).pop(result);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                onTap: () async {
                  Navigator.of(context).pop();
                  // Return the result directly
                  final result = await pickImageFromCamera();
                  if (context.mounted) {
                    Navigator.of(context).pop(result);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.cancel),
                title: const Text('Cancel'),
                onTap: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Direct gallery picker (fallback method)
  Future<File?> pickImageDirectly() async {
    try {
      // Try gallery first
      File? result = await pickImageFromGallery();
      if (result != null) return result;

      // If gallery fails, try camera
      result = await pickImageFromCamera();
      return result;
    } catch (e) {
      print('Error in direct image picker: $e');
      return null;
    }
  }

  // Save image to app directory
  Future<String?> saveImageToAppDirectory(
      File imageFile, String fileName) async {
    try {
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String imagesDir = path.join(appDir.path, 'images');

      // Create images directory if it doesn't exist
      final Directory imagesDirectory = Directory(imagesDir);
      if (!await imagesDirectory.exists()) {
        await imagesDirectory.create(recursive: true);
      }

      // Generate unique filename
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String extension = path.extension(imageFile.path);
      final String uniqueFileName = '${fileName}_$timestamp$extension';

      // Copy file to app directory
      final String newPath = path.join(imagesDir, uniqueFileName);
      final File savedFile = await imageFile.copy(newPath);

      return savedFile.path;
    } catch (e) {
      print('Error saving image: $e');
      return null;
    }
  }

  // Delete image file
  Future<bool> deleteImage(String imagePath) async {
    try {
      final File file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting image: $e');
      return false;
    }
  }

  // Get image file from path
  File? getImageFile(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return null;

    final File file = File(imagePath);
    final exists = file.existsSync();
    print('Debug: Checking file $imagePath - exists: $exists');
    return exists ? file : null;
  }

  // Check if image path is a local file
  bool isLocalImage(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return false;
    return !imagePath.startsWith('http');
  }

  // Validate if file is a valid image format
  Future<bool> _isValidImageFile(File file) async {
    try {
      // Check file extension
      final extension = path.extension(file.path).toLowerCase();
      final validExtensions = [
        '.jpg',
        '.jpeg',
        '.png',
        '.gif',
        '.bmp',
        '.webp'
      ];

      if (!validExtensions.contains(extension)) {
        print('Invalid file extension: $extension');
        return false;
      }

      // Try to read the file as bytes to validate it's not corrupted
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        print('File is empty');
        return false;
      }

      // Basic image format validation by checking file headers
      if (bytes.length < 4) {
        print('File too small to be a valid image');
        return false;
      }

      // Check for common image file signatures
      final header = bytes.take(4).toList();

      // JPEG: FF D8 FF
      if (header[0] == 0xFF && header[1] == 0xD8 && header[2] == 0xFF) {
        return true;
      }

      // PNG: 89 50 4E 47
      if (header[0] == 0x89 &&
          header[1] == 0x50 &&
          header[2] == 0x4E &&
          header[3] == 0x47) {
        return true;
      }

      // GIF: 47 49 46 38
      if (header[0] == 0x47 &&
          header[1] == 0x49 &&
          header[2] == 0x46 &&
          header[3] == 0x38) {
        return true;
      }

      // BMP: 42 4D
      if (header[0] == 0x42 && header[1] == 0x4D) {
        return true;
      }

      // WebP: 52 49 46 46 (RIFF)
      if (header[0] == 0x52 &&
          header[1] == 0x49 &&
          header[2] == 0x46 &&
          header[3] == 0x46) {
        return true;
      }

      print('File does not have a valid image header');
      return false;
    } catch (e) {
      print('Error validating image file: $e');
      return false;
    }
  }

  // Get image widget for display
  Widget getImageWidget(
    String? imagePath, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    BorderRadius? borderRadius,
    Widget? placeholder,
    Widget? errorWidget,
  }) {
    if (imagePath == null || imagePath.isEmpty) {
      return placeholder ??
          Container(
            width: width,
            height: height,
            color: Colors.grey[300],
            child: const Icon(Icons.image, color: Colors.grey),
          );
    }

    if (isLocalImage(imagePath)) {
      // Local image
      final File? file = getImageFile(imagePath);
      if (file != null) {
        return ClipRRect(
          borderRadius: borderRadius ?? BorderRadius.zero,
          child: Image.file(
            file,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (context, error, stackTrace) {
              print('Error loading local image: $error');
              return errorWidget ??
                  Container(
                    width: width,
                    height: height,
                    color: Colors.grey[300],
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.broken_image, color: Colors.grey),
                        const SizedBox(height: 4),
                        Text(
                          'Invalid image',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
            },
          ),
        );
      }
    } else {
      // Network image
      return ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.zero,
        child: Image.network(
          imagePath,
          width: width,
          height: height,
          fit: fit,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              width: width,
              height: height,
              color: Colors.grey[300],
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            print('Error loading network image: $error');
            return errorWidget ??
                Container(
                  width: width,
                  height: height,
                  color: Colors.grey[300],
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.broken_image, color: Colors.grey),
                      const SizedBox(height: 4),
                      Text(
                        'Failed to load',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                );
          },
        ),
      );
    }

    return errorWidget ??
        Container(
          width: width,
          height: height,
          color: Colors.grey[300],
          child: const Icon(Icons.broken_image, color: Colors.grey),
        );
  }
}
