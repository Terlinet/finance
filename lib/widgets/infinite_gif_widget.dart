import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class InfiniteGifWidget extends StatefulWidget {
  const InfiniteGifWidget({
    super.key,
    required this.assetPath,
    this.height,
  });

  final String assetPath;
  final double? height;

  @override
  State<InfiniteGifWidget> createState() => _InfiniteGifWidgetState();
}

class _InfiniteGifWidgetState extends State<InfiniteGifWidget> {
  ui.Codec? _codec;
  List<ui.Image> _frames = [];
  List<Duration> _frameDurations = [];
  int _currentIndex = 0;
  bool _isLoaded = false;
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    _initGif();
  }

  Future<void> _initGif() async {
    try {
      final data = await rootBundle.load(widget.assetPath);
      final bytes = data.buffer.asUint8List();
      _codec = await ui.instantiateImageCodec(bytes);

      final frameCount = _codec!.frameCount;
      List<ui.Image> loadedFrames = [];
      List<Duration> loadedDurations = [];

      for (int i = 0; i < frameCount; i++) {
        final frameInfo = await _codec!.getNextFrame();
        loadedFrames.add(frameInfo.image);
        // Ensure minimum duration of 40ms to avoid freezing
        final duration = frameInfo.duration.inMilliseconds < 20
            ? const Duration(milliseconds: 100)
            : frameInfo.duration;
        loadedDurations.add(duration);
      }

      if (mounted) {
        setState(() {
          _frames = loadedFrames;
          _frameDurations = loadedDurations;
          _isLoaded = true;
        });
        if (_frames.isNotEmpty) {
          _scheduleNextFrame();
        }
      }
    } catch (e) {
      debugPrint("Error loading gif codec: $e");
    }
  }

  void _scheduleNextFrame() {
    if (!mounted || !_isActive || _frames.isEmpty) return;
    final duration = _frameDurations[_currentIndex];
    Future.delayed(duration, () {
      if (!mounted || !_isActive) return;
      setState(() {
        _currentIndex = (_currentIndex + 1) % _frames.length;
      });
      _scheduleNextFrame();
    });
  }

  @override
  void dispose() {
    _isActive = false;
    for (var frame in _frames) {
      frame.dispose();
    }
    _codec?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded || _frames.isEmpty) {
      return SizedBox(height: widget.height ?? 100);
    }

    return SizedBox(
      height: widget.height,
      child: RawImage(
        image: _frames[_currentIndex],
        fit: BoxFit.contain,
      ),
    );
  }
}
