import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/primary_button.dart';

class FaceCheckInScreen extends StatefulWidget {
  const FaceCheckInScreen({super.key});

  @override
  State<FaceCheckInScreen> createState() => _FaceCheckInScreenState();
}

class _FaceCheckInScreenState extends State<FaceCheckInScreen> {
  CameraController? _cameraController;
  final FaceDetector _faceDetector = FaceDetector(options: FaceDetectorOptions(enableTracking: true, enableClassification: true));
  bool _isBusy = false;
  String _status = "Align your face for Check-in";
  bool _faceDetected = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    _cameraController = CameraController(
      cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.front, orElse: () => cameras.first),
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await _cameraController?.initialize();
    _cameraController?.startImageStream(_processCameraImage);
    if (mounted) setState(() {});
  }

  void _processCameraImage(CameraImage image) async {
    if (_isBusy) return;
    _isBusy = true;

    try {
      final inputImage = _inputImageFromCameraImage(image);
      if (inputImage == null) return;

      final faces = await _faceDetector.processImage(inputImage);
      
      setState(() {
        if (faces.isNotEmpty) {
          final face = faces.first;
          // Simple Liveness Check: Blink or Smile check (optional)
          bool isLikelyReal = (face.smilingProbability ?? 0) > 0.1 || (face.leftEyeOpenProbability ?? 1) < 0.9;
          
          _faceDetected = true;
          _status = isLikelyReal ? "Real face detected! Hold still." : "Please smile or blink to verify liveness.";
        } else {
          _faceDetected = false;
          _status = "No face detected.";
        }
      });
    } catch (e) {
      debugPrint("Face detection error: $e");
    } finally {
      _isBusy = false;
    }
  }

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    final camera = _cameraController?.description;
    if (camera == null) return null;
    final rotation = InputImageRotationValue.fromRawValue(camera.sensorOrientation);
    if (rotation == null) return null;
    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) return null;

    final bytes = _concatenatePlanes(image.planes);

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes[0].bytesPerRow,
      ),
    );
  }

  Uint8List _concatenatePlanes(List<Plane> planes) {
    final allBytes = WriteBuffer();
    for (final Plane plane in planes) {
      allBytes.putUint8List(plane.bytes);
    }
    return allBytes.done().buffer.asUint8List();
  }

  void _checkIn() async {
    if (_cameraController == null || !_faceDetected) return;
    
    setState(() => _isLoading = true);
    try {
      await _cameraController?.stopImageStream();
      final image = await _cameraController?.takePicture();
      
      if (image != null) {
        final result = await GymService().faceCheckIn(image.path);
        if (!mounted) return;
        
        bool success = result['success'] ?? false;
        
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(success ? "Check-in Successful" : "Check-in Failed"),
            content: Text(result['message'] ?? "Unknown error"),
            actions: [
              TextButton(onPressed: () {
                Navigator.pop(ctx);
                if (success) Navigator.pop(context);
                else _cameraController?.startImageStream(_processCameraImage);
              }, child: const Text("OK"))
            ],
          )
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      _cameraController?.startImageStream(_processCameraImage);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _faceDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Facial Check-In')),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                CameraPreview(_cameraController!),
                Container(
                  width: 250,
                  height: 300,
                  decoration: BoxDecoration(
                    border: Border.all(color: _faceDetected ? AppColors.orange : Colors.white54, width: 2),
                    borderRadius: BorderRadius.circular(150),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(_status, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _faceDetected ? AppColors.orange : AppColors.muted)),
                const SizedBox(height: 24),
                _isLoading
                    ? const CircularProgressIndicator(color: AppColors.orange)
                    : PrimaryButton(
                        text: 'VERIFY & CHECK-IN',
                        onPressed: _faceDetected ? _checkIn : null,
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
