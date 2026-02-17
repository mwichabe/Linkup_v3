import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:dio/dio.dart' as dio;
import 'dart:io';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';

class CreateReelView extends StatefulWidget {
  const CreateReelView({super.key});

  @override
  State<CreateReelView> createState() => _CreateReelViewState();
}

class _CreateReelViewState extends State<CreateReelView> {
  final _captionController = TextEditingController();
  final _api = ApiService();
  File? _selectedVideo;
  VideoPlayerController? _videoController;
  bool _isPosting = false;
  bool _isPlaying = false;

  @override
  void dispose() {
    _captionController.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _pickVideo(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickVideo(
      source: source,
      maxDuration: const Duration(seconds: 60), // Instagram reels limit
    );

    if (pickedFile != null) {
      setState(() {
        _selectedVideo = File(pickedFile.path);
      });
      _initializeVideoPlayer();
    }
  }

  Future<void> _initializeVideoPlayer() async {
    if (_selectedVideo != null) {
      _videoController = VideoPlayerController.file(_selectedVideo!)
        ..initialize().then((_) {
          setState(() {});
          _videoController!.setLooping(true);
        });
    }
  }

  void _togglePlayPause() {
    if (_videoController != null) {
      setState(() {
        if (_isPlaying) {
          _videoController!.pause();
        } else {
          _videoController!.play();
        }
        _isPlaying = !_isPlaying;
      });
    }
  }

  Future<void> _createReel() async {
    if (_selectedVideo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a video')),
      );
      return;
    }

    setState(() => _isPosting = true);

    try {
      // Create FormData for the reel
      final formData = dio.FormData.fromMap({
        'caption': _captionController.text.trim(),
        'type': 'reel',
        'media': await dio.MultipartFile.fromFile(
          _selectedVideo!.path,
          filename: 'reel_video.mp4',
        ),
      });

      await _api.createPost(formData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reel posted successfully!')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      debugPrint('Failed to create reel');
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
          SnackBar(content: Text('Failed to create reel: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPosting = false);
      }
    }
  }

  void _showVideoSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.videocam),
              title: const Text('Record Video'),
              onTap: () {
                Navigator.of(context).pop();
                _pickVideo(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.video_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.of(context).pop();
                _pickVideo(ImageSource.gallery);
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
          'Create Reel',
          style: TextStyle(color: LinkUpColors.textPrimary),
        ),
        leading: IconButton(
          icon: Icon(Icons.close, color: LinkUpColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          TextButton(
            onPressed: _isPosting ? null : _createReel,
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Video selection area
            GestureDetector(
              onTap: _showVideoSourceDialog,
              child: Container(
                width: double.infinity,
                height: 400,
                decoration: BoxDecoration(
                  color: LinkUpColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: LinkUpColors.tertiary,
                    width: 2,
                    style: _selectedVideo == null
                        ? BorderStyle.solid
                        : BorderStyle.none,
                  ),
                ),
                child: _selectedVideo != null &&
                        _videoController != null &&
                        _videoController!.value.isInitialized
                    ? Stack(
                        alignment: Alignment.center,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: AspectRatio(
                              aspectRatio: _videoController!.value.aspectRatio,
                              child: VideoPlayer(_videoController!),
                            ),
                          ),
                          // Play/pause overlay
                          GestureDetector(
                            onTap: _togglePlayPause,
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.5),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _isPlaying ? Icons.pause : Icons.play_arrow,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.video_camera_back,
                            size: 64,
                            color: LinkUpColors.textSecondary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Tap to add a video',
                            style: TextStyle(
                              color: LinkUpColors.textSecondary,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Up to 60 seconds',
                            style: TextStyle(
                              color:
                                  LinkUpColors.textSecondary.withOpacity(0.7),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            if (_selectedVideo != null) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _showVideoSourceDialog,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Change Video'),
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
              maxLength: 2200, // Instagram reel caption limit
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

            const SizedBox(height: 32),

            // Post button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isPosting ? null : _createReel,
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
                        'Share Reel',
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
