import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../models/sample.dart';
import '../services/channel_decoder_pool.dart';
import '../services/file_stream_service.dart';
import '../services/playback_scheduler.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _dataAsset = 'assets/input-sattva-2018-Sep-18-10-17-01.txt';
  static const _videoAsset = 'assets/promotional_video.mp4';

  VideoPlayerController? _video;
  ChannelDecoderPool? _decoders;
  FileStreamService? _fileStream;
  Stream<ChannelDisplayState>? _displayStream;

  var _ready = false;
  String? _error;
  List<double> _values = [0, 0, 0, 0];

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    try {
      _video = VideoPlayerController.asset(_videoAsset);
      await _video!.initialize();
      // Set the video to loop
      await _video!.setLooping(true);
      _video!.play();

      final data = await rootBundle.load(_dataAsset);
      final bytes = data.buffer.asUint8List();

      _decoders = ChannelDecoderPool();
      await _decoders!.start();

      // Start the file stream service
      _fileStream = FileStreamService(_decoders!);
      final decoded = _fileStream!.start(bytes);
      _displayStream = PlaybackScheduler().run(decoded);

      // Listen for the display stream
      _displayStream!.listen(
        (state) {
          if (!mounted) return;
          setState(() => _values = state.values);
        },
        onDone: () {
          print('done ${_values[0].toInt()}');
        },
      );

      if (mounted) {
        setState(() {
          _ready = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
        });
      }
    }
  }

  @override
  void dispose() {
    _video?.dispose();
    _fileStream?.stop();
    _decoders?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(body: Center(child: Text(_error!)));
    }

    if (!_ready || _video == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: _video!.value.aspectRatio,
              child: VideoPlayer(_video!),
            ),
            // Play/pause button
            ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: _video!,
              builder: (context, value, child) {
                return IconButton(
                  iconSize: 40,
                  icon: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
                  onPressed: () {
                    if (value.isPlaying) {
                      _video!.pause();
                    } else {
                      _video!.play();
                    }
                  },
                );
              },
            ),
            const SizedBox(height: 8),
            _channelRow(1, _values[0]),
            _channelRow(2, _values[1]),
            _channelRow(3, _values[2]),
            _channelRow(4, _values[3]),
          ],
        ),
      ),
    );
  }

  Widget _channelRow(int n, double v) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        'Channel $n: ${v.toStringAsFixed(0)}',
        style: const TextStyle(fontSize: 18),
      ),
    );
  }
}
