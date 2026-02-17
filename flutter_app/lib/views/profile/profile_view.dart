import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart' as dio;
import 'dart:io';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';

class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: LinkUpColors.bg,
        appBar: AppBar(title: const Text('Activity')),
        body: Center(
            child: Text('Notifications',
                style: TextStyle(color: LinkUpColors.textSecondary))),
      );
}

class ProfileView extends StatelessWidget {
  final String username;
  final bool isOwnProfile;
  const ProfileView(
      {super.key, required this.username, this.isOwnProfile = false});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: LinkUpColors.bg,
        appBar: AppBar(title: Text(username)),
        body: Center(
            child: Text('Profile: $username',
                style: TextStyle(color: LinkUpColors.textSecondary))),
      );
}

class CreatePostView extends StatefulWidget {
  const CreatePostView({super.key});

  @override
  State<CreatePostView> createState() => _CreatePostViewState();
}

class _CreatePostViewState extends State<CreatePostView> {
  final _captionController = TextEditingController();
  final _api = ApiService();
  File? _selectedImage;
  bool _isPosting = false;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: source,
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _createPost() async {
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an image')),
      );
      return;
    }

    setState(() => _isPosting = true);

    try {
      // Create FormData for the post
      final formData = dio.FormData.fromMap({
        'caption': _captionController.text.trim(),
        'media': await dio.MultipartFile.fromFile(
          _selectedImage!.path,
          filename: 'post_image.jpg',
        ),
      });

      await _api.createPost(formData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Post created successfully!')),
        );
        Navigator.of(context).pop(); // Go back to previous screen
      }
    } catch (e) {
      debugPrint('❌ Failed to create post');
      debugPrint('Error type: ${e.runtimeType}');
      if (e is dio.DioException) {
        debugPrint('DioException: ${e.message}');
        debugPrint('Status code: ${e.response?.statusCode}');
        debugPrint('Response data: ${e.response?.data}');
        debugPrint('Request data: ${e.requestOptions.data}');
      } else {
        debugPrint('Other error: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create post: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPosting = false);
      }
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LinkUpColors.bg,
      appBar: AppBar(
        backgroundColor: LinkUpColors.bg,
        elevation: 0,
        title: Text(
          'Create Post',
          style: TextStyle(color: LinkUpColors.textPrimary),
        ),
        leading: IconButton(
          icon: Icon(Icons.close, color: LinkUpColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          TextButton(
            onPressed: _isPosting ? null : _createPost,
            child: _isPosting
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(LinkUpColors.primary),
                    ),
                  )
                : Text(
                    'Post',
                    style: TextStyle(
                      color: LinkUpColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image selection area
            GestureDetector(
              onTap: _showImageSourceDialog,
              child: Container(
                width: double.infinity,
                height: 300,
                decoration: BoxDecoration(
                  color: LinkUpColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: LinkUpColors.tertiary,
                    width: 2,
                    style: _selectedImage == null
                        ? BorderStyle.solid
                        : BorderStyle.none,
                  ),
                ),
                child: _selectedImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(
                          _selectedImage!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo,
                            size: 64,
                            color: LinkUpColors.textSecondary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Tap to add a photo',
                            style: TextStyle(
                              color: LinkUpColors.textSecondary,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            if (_selectedImage != null) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _showImageSourceDialog,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Change Photo'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: LinkUpColors.surface,
                        foregroundColor: LinkUpColors.textPrimary,
                        elevation: 0,
                        side: BorderSide(color: LinkUpColors.tertiary),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 24),

            // Caption input
            Text(
              'Caption',
              style: TextStyle(
                color: LinkUpColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _captionController,
              maxLines: 5,
              maxLength: 500,
              decoration: InputDecoration(
                hintText: 'Write a caption...',
                hintStyle: TextStyle(color: LinkUpColors.textSecondary),
                filled: true,
                fillColor: LinkUpColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: LinkUpColors.tertiary),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: LinkUpColors.tertiary),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: LinkUpColors.primary),
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
              style: TextStyle(color: LinkUpColors.textPrimary),
            ),

            const SizedBox(height: 16),

            // AI Caption suggestion button
            if (_selectedImage != null)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        // TODO: Implement AI caption generation
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('AI caption feature coming soon!')),
                        );
                      },
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Generate AI Caption'),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: LinkUpColors.primary),
                        foregroundColor: LinkUpColors.primary,
                      ),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 32),

            // Post button (also in app bar, but good to have here too)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isPosting ? null : _createPost,
                style: ElevatedButton.styleFrom(
                  backgroundColor: LinkUpColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isPosting
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Share Post',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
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
