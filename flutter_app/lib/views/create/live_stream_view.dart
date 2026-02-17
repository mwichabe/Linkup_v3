import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';

class LiveStreamView extends StatefulWidget {
  const LiveStreamView({super.key});

  @override
  State<LiveStreamView> createState() => _LiveStreamViewState();
}

class _LiveStreamViewState extends State<LiveStreamView> {
  final _api = ApiService();
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isStreaming = false;
  bool _isInitialized = false;
  bool _isFrontCamera = false;
  int _viewerCount = 0;
  String? _streamId;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();

      if (_cameras.isNotEmpty) {
        _cameraController = CameraController(
          _cameras[_isFrontCamera ? 1 : 0],
          ResolutionPreset.high,
          enableAudio: true,
        );

        await _cameraController!.initialize();
        setState(() => _isInitialized = true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Failed to initialize camera: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2) return;

    setState(() => _isInitialized = false);

    _isFrontCamera = !_isFrontCamera;

    await _cameraController?.dispose();

    _cameraController = CameraController(
      _cameras[_isFrontCamera ? 1 : 0],
      ResolutionPreset.high,
      enableAudio: true,
    );

    await _cameraController!.initialize();
    setState(() => _isInitialized = true);
  }

  Future<void> _startLiveStream() async {
    if (_isStreaming) return;

    setState(() => _isStreaming = true);

    try {
      // Start the live stream on the backend
      final response = await _api.startLiveStream({
        'title': 'Live Stream',
        'description': 'Broadcasting live from LinkUp',
      });

      _streamId = response['streamId'];

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Live stream started!')),
        );

        // Simulate viewer count updates
        _simulateViewerUpdates();
      }
    } catch (e) {
      setState(() => _isStreaming = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Failed to start live stream: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _stopLiveStream() async {
    if (!_isStreaming || _streamId == null) return;

    try {
      await _api.endLiveStream(_streamId!);
    } catch (e) {
      // Continue with stopping the stream even if API call fails
    }

    setState(() {
      _isStreaming = false;
      _viewerCount = 0;
      _streamId = null;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Live stream ended')),
      );
      Navigator.of(context).pop();
    }
  }

  void _simulateViewerUpdates() {
    // Simulate viewer count increasing
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _isStreaming) {
        setState(() => _viewerCount = 1 + (_viewerCount * 2));
        _simulateViewerUpdates();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview
          if (_isInitialized && _cameraController != null)
            SizedBox.expand(
              child: CameraPreview(_cameraController!),
            )
          else
            const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
              ),
            ),

          // Live streaming overlay
          if (_isStreaming) ...[
            // Live indicator
            Positioned(
              top: 50,
              left: 20,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'LIVE',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Viewer count
            Positioned(
              top: 50,
              right: 20,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.visibility,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$_viewerCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Comments section (placeholder)
            Positioned(
              bottom: 120,
              left: 20,
              right: 80,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text(
                    'Live Comments\n(Coming Soon)',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),

            // End stream button
            Positioned(
              bottom: 40,
              left: 20,
              right: 20,
              child: ElevatedButton(
                onPressed: _stopLiveStream,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'End Live Stream',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ] else ...[
            // Pre-stream UI
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.3),
                      Colors.black.withOpacity(0.7),
                    ],
                  ),
                ),
              ),
            ),

            // Camera controls
            Positioned(
              top: 50,
              right: 20,
              child: Column(
                children: [
                  // Switch camera
                  if (_cameras.length > 1)
                    FloatingActionButton(
                      onPressed: _switchCamera,
                      backgroundColor: Colors.black.withOpacity(0.5),
                      child: const Icon(Icons.flip_camera_ios,
                          color: Colors.white),
                    ),

                  const SizedBox(height: 16),

                  // Close button
                  FloatingActionButton(
                    onPressed: () => Navigator.of(context).pop(),
                    backgroundColor: Colors.black.withOpacity(0.5),
                    child: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),

            // Stream setup
            Positioned(
              bottom: 120,
              left: 20,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ready to go live?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Share your moment with your followers in real-time',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Say something about your live...',
                      hintStyle:
                          TextStyle(color: Colors.white.withOpacity(0.6)),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.1),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                    style: const TextStyle(color: Colors.white),
                    maxLines: 2,
                  ),
                ],
              ),
            ),

            // Go Live button
            Positioned(
              bottom: 40,
              left: 20,
              right: 20,
              child: ElevatedButton(
                onPressed: _startLiveStream,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Go Live',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
