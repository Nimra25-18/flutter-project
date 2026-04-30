import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:figma_project/services/firestore_service.dart';

class SessionPlayerPage extends StatefulWidget {
  final String sessionTitle;
  final String courseTitle;
  final Color themeColor;

  const SessionPlayerPage({
    super.key,
    required this.sessionTitle,
    required this.courseTitle,
    required this.themeColor,
  });

  @override
  State<SessionPlayerPage> createState() => _SessionPlayerPageState();
}

class _SessionPlayerPageState extends State<SessionPlayerPage> {
  late final AudioPlayer _player;
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  // Free meditation audio URLs (no sign-up, no cost)
  static const List<String> _audioUrls = [
    "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3",
    "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3",
    "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3",
  ];

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _initAudio();
  }

  Future<void> _initAudio() async {
    // Pick a URL based on session title hash so each session feels unique
    final urlIndex = widget.sessionTitle.hashCode.abs() % _audioUrls.length;
    try {
      await _player.setUrl(_audioUrls[urlIndex]);
      _player.durationStream.listen((d) {
        if (mounted && d != null) setState(() => _duration = d);
      });
      _player.positionStream.listen((p) {
        if (mounted) setState(() => _position = p);
      });
      _player.playerStateStream.listen((state) {
        if (mounted) {
          setState(() => _isPlaying = state.playing);
        }
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    // Save listening time to Firestore when leaving the player
    final minutes = _position.inSeconds ~/ 60;
    if (minutes > 0) {
      FirestoreService().incrementMinutesListened(minutes);
    }
    _player.dispose();
    super.dispose();
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_duration.inSeconds > 0)
        ? _position.inSeconds / _duration.inSeconds
        : 0.0;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              widget.themeColor.withAlpha(200),
              widget.themeColor.withAlpha(50),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 50, height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(128),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.keyboard_arrow_down,
                            color: Colors.black87, size: 30),
                      ),
                    ),
                    Row(children: [
                      _iconBtn(Icons.favorite_border),
                      const SizedBox(width: 15),
                      _iconBtn(Icons.download_rounded),
                    ]),
                  ],
                ),
              ),

              const Spacer(),

              // Visual orb
              Container(
                width: 250, height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.themeColor.withAlpha(80),
                  boxShadow: [
                    BoxShadow(
                      color: widget.themeColor.withAlpha(80),
                      blurRadius: 50,
                      spreadRadius: 20,
                    )
                  ],
                ),
                child: Center(
                  child: Container(
                    width: 150, height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.themeColor,
                    ),
                    child: const Icon(Icons.graphic_eq,
                        color: Colors.white, size: 50),
                  ),
                ),
              ),

              const Spacer(),

              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  widget.sessionTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.courseTitle.toUpperCase(),
                style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5),
              ),

              const SizedBox(height: 40),

              // Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    iconSize: 35,
                    icon: const Icon(Icons.replay_10, color: Colors.black54),
                    onPressed: () {
                      final newPos = _position - const Duration(seconds: 10);
                      _player.seek(newPos < Duration.zero ? Duration.zero : newPos);
                    },
                  ),
                  const SizedBox(width: 30),
                  GestureDetector(
                    onTap: () {
                      _isPlaying ? _player.pause() : _player.play();
                    },
                    child: Container(
                      width: 80, height: 80,
                      decoration: const BoxDecoration(
                          color: Color(0xFF333242), shape: BoxShape.circle),
                      child: Icon(
                        _isPlaying ? Icons.pause : Icons.play_arrow,
                        color: Colors.white, size: 40,
                      ),
                    ),
                  ),
                  const SizedBox(width: 30),
                  IconButton(
                    iconSize: 35,
                    icon: const Icon(Icons.forward_10, color: Colors.black54),
                    onPressed: () {
                      final newPos = _position + const Duration(seconds: 10);
                      _player.seek(newPos > _duration ? _duration : newPos);
                    },
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // Slider
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  children: [
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: widget.themeColor,
                        inactiveTrackColor: widget.themeColor.withAlpha(60),
                        thumbColor: widget.themeColor,
                        trackHeight: 6,
                        thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 8),
                      ),
                      child: Slider(
                        value: progress.clamp(0.0, 1.0),
                        onChanged: (v) {
                          final seekTo = Duration(
                              seconds: (v * _duration.inSeconds).round());
                          _player.seek(seekTo);
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_fmt(_position),
                              style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade700,
                                  fontWeight: FontWeight.w500)),
                          Text(_fmt(_duration),
                              style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade700,
                                  fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconBtn(IconData icon) {
    return Container(
      width: 50, height: 50,
      decoration: BoxDecoration(
          color: Colors.white.withAlpha(128), shape: BoxShape.circle),
      child: Icon(icon, color: Colors.black87),
    );
  }
}