import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/constants/app_colors.dart';
import '../providers/extraction_provider.dart';

class CameraCaptureModal extends StatefulWidget {
  const CameraCaptureModal({super.key});

  @override
  State<CameraCaptureModal> createState() => _CameraCaptureModalState();
}

class _CameraCaptureModalState extends State<CameraCaptureModal> {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  int _selectedCameraIndex = 0;
  bool _isInitializing = true;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        _controller = CameraController(
          _cameras![_selectedCameraIndex],
          ResolutionPreset.high,
          enableAudio: false,
        );
        await _controller!.initialize();
      } else {
        _errorMsg = 'No camera hardware found on device.';
      }
    } catch (e) {
      _errorMsg = 'Unable to access camera permission or hardware.';
    } finally {
      if (mounted) {
        setState(() => _isInitializing = false);
      }
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras != null && _cameras!.length > 1) {
      _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras!.length;
      setState(() => _isInitializing = true);
      await _controller?.dispose();
      _controller = CameraController(
        _cameras![_selectedCameraIndex],
        ResolutionPreset.high,
        enableAudio: false,
      );
      await _controller!.initialize();
      if (mounted) {
        setState(() => _isInitializing = false);
      }
    }
  }

  Future<void> _takePicture() async {
    if (_controller != null && _controller!.value.isInitialized) {
      try {
        final image = await _controller!.takePicture();
        final bytes = await image.readAsBytes();
        final base64String = 'data:image/jpeg;base64,${bytesToString(bytes)}';

        if (mounted) {
          final provider = context.read<ExtractionProvider>();
          provider.setImageData(
            base64Data: base64String,
            mimeType: 'image/jpeg',
            fileName: 'camera_capture.jpg',
          );
          provider.setCameraOpen(false);
        }
      } catch (e) {
        setState(() => _errorMsg = 'Failed to capture camera photo.');
      }
    }
  }

  String bytesToString(List<int> bytes) {
    return Uri.dataFromBytes(bytes, mimeType: 'image/jpeg').data.content;
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExtractionProvider>();
    if (!provider.isCameraOpen) return const SizedBox.shrink();

    return Material(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: Container(
          maxWidth: 600,
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.slate900,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.slate800),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(LucideIcons.camera, size: 20, color: Colors.blueAccent),
                        SizedBox(width: 8),
                        Text(
                          'Capture Document Photo',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(LucideIcons.x, color: AppColors.slate400),
                      onPressed: () => provider.setCameraOpen(false),
                    ),
                  ],
                ),
              ),

              // Viewfinder / Preview
              Container(
                height: 360,
                width: double.infinity,
                color: Colors.black,
                child: _isInitializing
                    ? const Center(
                        child: CircularProgressIndicator(color: AppColors.indigo600))
                    : _errorMsg != null
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Text(
                                _errorMsg!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: AppColors.red500),
                              ),
                            ),
                          )
                        : _controller != null && _controller!.value.isInitialized
                            ? Stack(
                                children: [
                                  CameraPreview(_controller!),
                                  // Document Alignment Frame
                                  Container(
                                    margin: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.blueAccent.withOpacity(0.8),
                                        width: 2,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  const Align(
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Align document within frame',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        backgroundColor: Colors.black54,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : const Center(
                                child: Text('Camera unavailable',
                                    style: TextStyle(color: Colors.white70)),
                              ),
              ),

              // Action Bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _switchCamera,
                      icon: const Icon(LucideIcons.refreshCw, size: 14),
                      label: const Text('Switch Camera'),
                    ),
                    GestureDetector(
                      onTap: _takePicture,
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.indigo600,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.indigo600.withOpacity(0.4),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Icon(LucideIcons.camera, color: Colors.white, size: 24),
                      ),
                    ),
                    TextButton(
                      onPressed: () => provider.setCameraOpen(false),
                      child: const Text('Cancel', style: TextStyle(color: AppColors.slate400)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
