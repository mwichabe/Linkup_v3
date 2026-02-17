import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:dio/dio.dart' as dio;
import 'dart:io';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';

class CreateStoryView extends StatefulWidget {
  const CreateStoryView({super.key});

  @override
  State<CreateStoryView> createState() => _CreateStoryViewState();
}

class _CreateStoryViewState extends State<CreateStoryView> {
  final _api = ApiService();
  File? _selectedMedia;
  VideoPlayerController? _videoController;
  bool _isVideo = false;
  bool _isPosting = false;
  int _selectedDuration = 5; // Default story duration in seconds

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _pickMedia(ImageSource source) async {
    final picker = ImagePicker();

    if (source == ImageSource.camera) {
      // Show options for photo or video
      showModalBottomSheet(
        context: context,
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take Photo'),
                onTap: () async {
                  Navigator.of(context).pop();
                  final pickedFile = await picker.pickImage(
                    source: ImageSource.camera,
                    maxWidth: 1080,
                    maxHeight: 1920,
                    imageQuality: 85,
                  );
                  if (pickedFile != null) {
                    setState(() {
                      _selectedMedia = File(pickedFile.path);
                      _isVideo = false;
                    });
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.videocam),
                title: const Text('Record Video'),
                subtitle: const Text('Up to 15 seconds'),
                onTap: () async {
                  Navigator.of(context).pop();
                  final pickedFile = await picker.pickVideo(
                    source: ImageSource.camera,
                    maxDuration: const Duration(seconds: 15),
                  );
                  if (pickedFile != null) {
                    setState(() {
                      _selectedMedia = File(pickedFile.path);
                      _isVideo = true;
                    });
                    _initializeVideoPlayer();
                  }
                },
              ),
            ],
          ),
        ),
      );
    } else {
      // From gallery - can be either photo or video
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        setState(() {
          _selectedMedia = File(pickedFile.path);
          _isVideo = false;
        });
      }
    }
  }

  Future<void> _initializeVideoPlayer() async {
    if (_selectedMedia != null && _isVideo) {
      _videoController = VideoPlayerController.file(_selectedMedia!)
        ..initialize().then((_) {
          setState(() {});
          _videoController!.setLooping(true);
          _videoController!.play();
        });
    }
  }

  Future<void> _createStory() async {
    if (_selectedMedia == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a photo or video')),
      );
      return;
    }

    setState(() => _isPosting = true);

    try {
      final formData = dio.FormData.fromMap({
        'duration': _selectedDuration,
        'media': await dio.MultipartFile.fromFile(
          _selectedMedia!.path,
          filename: _isVideo ? 'story_video.mp4' : 'story_image.jpg',
        ),
      });

      await _api.createStory(formData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Story posted successfully!')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create story: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPosting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LinkUpColors.bg,
      appBar: AppBar(
        backgroundColor: LinkUpColors.bg,
        elevation: 0,
        title: Text(
          'Create Story',
          style: TextStyle(color: LinkUpColors.textPrimary),
        ),
        leading: IconButton(
          icon: Icon(Icons.close, color: LinkUpColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          TextButton(
            onPressed: _isPosting ? null : _createStory,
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
                    'Share',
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
          children: [
            const SizedBox(height: 40), // Space for camera button

            // Media preview area
            GestureDetector(
              onTap: () => _pickMedia(ImageSource.camera),
              child: Container(
                width: double.infinity,
                height: 500,
                decoration: BoxDecoration(
                  color: LinkUpColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: LinkUpColors.tertiary,
                    width: 2,
                    style: _selectedMedia == null
                        ? BorderStyle.solid
                        : BorderStyle.none,
                  ),
                ),
                child: _selectedMedia != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: _isVideo &&
                                _videoController != null &&
                                _videoController!.value.isInitialized
                            ? AspectRatio(
                                aspectRatio:
                                    _videoController!.value.aspectRatio,
                                child: VideoPlayer(_videoController!),
                              )
                            : Image.file(
                                _selectedMedia!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                              ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.camera_alt,
                            size: 64,
                            color: LinkUpColors.textSecondary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Tap to capture',
                            style: TextStyle(
                              color: LinkUpColors.textSecondary,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            if (_selectedMedia != null) ...[
              const SizedBox(height: 16),

              // Duration selector for photos
              if (!_isVideo) ...[
                Text(
                  'Story Duration',
                  style: TextStyle(
                    color: LinkUpColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [3, 5, 10]
                      .map((duration) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: ChoiceChip(
                              label: Text('${duration}s'),
                              selected: _selectedDuration == duration,
                              onSelected: (selected) {
                                if (selected) {
                                  setState(() => _selectedDuration = duration);
                                }
                              },
                              selectedColor:
                                  LinkUpColors.primary.withOpacity(0.2),
                              backgroundColor: LinkUpColors.surface,
                            ),
                          ))
                      .toList(),
                ),
              ],

              const SizedBox(height: 16),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _pickMedia(ImageSource.camera),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retake'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: LinkUpColors.surface,
                        foregroundColor: LinkUpColors.textPrimary,
                        elevation: 0,
                        side: BorderSide(color: LinkUpColors.tertiary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _pickMedia(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Gallery'),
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

            const SizedBox(height: 32),

            // Share button
            if (_selectedMedia != null)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isPosting ? null : _createStory,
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
                      : Text(
                          'Share to Story',
                          style: const TextStyle(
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
