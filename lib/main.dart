import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const AzaPlayerApp());
}

class AzaPlayerApp extends StatelessWidget {
  const AzaPlayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aza Player',
      theme: ThemeData.light().copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        primaryColor: Colors.deepPurple,
      ),
      home: const PlaylistScreen(),
    );
  }
}

class Track {
  final String id;
  final String title;
  final String artist;
  final String url;
  final String image;

  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.url,
    required this.image,
  });
}

class PlaylistScreen extends StatefulWidget {
  const PlaylistScreen({super.key});

  @override
  State<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  final _audioPlayer = AudioPlayer();
  int? _currentIndex;
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  final List<Track> _tracks = const [
    Track(
      id: '1',
      title: 'Sample Aza 1',
      artist: 'Reciter 1',
      url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
      image: 'https://picsum.photos/200/200?random=1',
    ),
    Track(
      id: '2',
      title: 'Sample Aza 2',
      artist: 'Reciter 2',
      url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
      image: 'https://picsum.photos/200/200?random=2',
    ),
    Track(
      id: '3',
      title: 'Sample Aza 3',
      artist: 'Reciter 3',
      url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
      image: 'https://picsum.photos/200/200?random=3',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _audioPlayer.onPlayerStateChanged.listen((state) {
      setState(() {
        _isPlaying = state == PlayerState.playing;
      });
    });
    _audioPlayer.onDurationChanged.listen((d) {
      setState(() {
        _duration = d;
      });
    });
    _audioPlayer.onPositionChanged.listen((p) {
      setState(() {
        _position = p;
      });
    });
    _audioPlayer.onPlayerComplete.listen((event) {
      _playNext();
    });
  }

  Future<void> _playAt(int index) async {
    final track = _tracks[index];
    await _audioPlayer.stop();
    await _audioPlayer.play(UrlSource(track.url));
    setState(() {
      _currentIndex = index;
    });
  }

  Future<void> _togglePlayPause() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      if (_currentIndex == null) {
        await _playAt(0);
      } else {
        await _audioPlayer.resume();
      }
    }
  }

  Future<void> _playNext() async {
    if (_currentIndex == null) return;
    final nextIndex = (_currentIndex! + 1) % _tracks.length;
    await _playAt(nextIndex);
  }

  Future<void> _playPrevious() async {
    if (_currentIndex == null) return;
    final prevIndex = (_currentIndex! - 1) < 0 ? _tracks.length - 1 : _currentIndex! - 1;
    await _playAt(prevIndex);
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aza Player'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _tracks.length,
              itemBuilder: (context, index) {
                final track = _tracks[index];
                final selected = _currentIndex == index;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: SizedBox(
                    width: 56,
                    height: 56,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.network(
                        track.image,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.music_note)),
                      ),
                    ),
                  ),
                  title: Text(track.title),
                  subtitle: Text(track.artist),
                  trailing: selected
                      ? Icon(_isPlaying ? Icons.equalizer : Icons.pause, color: Theme.of(context).primaryColor)
                      : const Icon(Icons.play_arrow),
                  onTap: () => _playAt(index),
                );
              },
            ),
          ),
          _buildMiniPlayer(context),
        ],
      ),
    );
  }

  Widget _buildMiniPlayer(BuildContext context) {
    if (_currentIndex == null) {
      return const SizedBox(height: 72, child: Center(child: Text('Select a track to begin')));
    }
    final track = _tracks[_currentIndex!];
    final positionText = _formatDuration(_position);
    final durationText = _formatDuration(_duration);
    return Container(
      color: Colors.grey.shade100,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(track.image, width: 56, height: 56, fit: BoxFit.cover),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(track.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(track.artist, style: const TextStyle(color: Colors.black54, fontSize: 12)),
                  ],
                ),
              ),
              IconButton(icon: const Icon(Icons.skip_previous), onPressed: _playPrevious),
              IconButton(icon: Icon(_isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill), iconSize: 40, onPressed: _togglePlayPause),
              IconButton(icon: const Icon(Icons.skip_next), onPressed: _playNext),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(positionText, style: const TextStyle(fontSize: 12)),
              Expanded(
                child: Slider(
                  value: _position.inSeconds.toDouble().clamp(0, _duration.inSeconds.toDouble()),
                  max: _duration.inSeconds > 0 ? _duration.inSeconds.toDouble() : 1.0,
                  onChanged: (value) async {
                    final pos = Duration(seconds: value.toInt());
                    await _audioPlayer.seek(pos);
                  },
                ),
              ),
              Text(durationText, style: const TextStyle(fontSize: 12)),
            ],
          )
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    final min = d.inMinutes.toString().padLeft(2, '0');
    final sec = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$min:$sec';
  }
}
