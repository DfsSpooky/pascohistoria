import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../../core/theme/app_colors.dart';

class AudioGuidePlayer extends StatefulWidget {
  final String? audioUrl;

  const AudioGuidePlayer({
    super.key,
    this.audioUrl,
  });

  @override
  State<AudioGuidePlayer> createState() => _AudioGuidePlayerState();
}

class _AudioGuidePlayerState extends State<AudioGuidePlayer> {
  late final AudioPlayer _audioPlayer;
  PlayerState _playerState = PlayerState.stopped;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isLoading = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    
    // Set up listeners for audio player streams
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _playerState = state;
          if (state == PlayerState.playing) {
            _isLoading = false;
          }
        });
      }
    });

    _audioPlayer.onDurationChanged.listen((d) {
      if (mounted) {
        setState(() {
          _duration = d;
        });
      }
    });

    _audioPlayer.onPositionChanged.listen((p) {
      if (mounted) {
        setState(() {
          _position = p;
        });
      }
    });

    _audioPlayer.onLog.listen(
      (log) {},
      onError: (err) {
        if (mounted) {
          setState(() {
            _errorMsg = "Error de reproducción. Revisa tu conexión.";
            _isLoading = false;
          });
        }
      },
    );
  }

  @override
  void dispose() {
    // Release native resources
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _play() async {
    if (widget.audioUrl == null || widget.audioUrl!.isEmpty) return;
    
    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });

    try {
      await _audioPlayer.play(UrlSource(widget.audioUrl!));
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMsg = "No se pudo reproducir el audio.";
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _pause() async {
    await _audioPlayer.pause();
  }

  Future<void> _stop() async {
    await _audioPlayer.stop();
    if (mounted) {
      setState(() {
        _position = Duration.zero;
      });
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    if (widget.audioUrl == null || widget.audioUrl!.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.slateLight.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.slateLight),
        ),
        child: Row(
          children: [
            const Icon(Icons.music_off_rounded, color: AppColors.textLight),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Audioguía no disponible para este elemento.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      );
    }

    final isPlaying = _playerState == PlayerState.playing;
    final totalDurationStr = _formatDuration(_duration);
    final currentPositionStr = _formatDuration(_position);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slateLight),
        boxShadow: const [
          BoxShadow(
            color: Color(0x04000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Player Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.tealLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.headphones_rounded,
                  color: AppColors.tealPrimary,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Audioguía Relato Histórico',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slateDark,
                      ),
                    ),
                    Text(
                      'Escucha la narración oficial',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (_isLoading)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.tealPrimary,
                  ),
                ),
            ],
          ),
          
          if (_errorMsg != null) ...[
            const SizedBox(height: 10),
            Text(
              _errorMsg!,
              style: const TextStyle(color: Colors.redAccent, fontSize: 11),
            ),
          ],

          const SizedBox(height: 16),

          // Player Controls and Slider
          Row(
            children: [
              // Play/Pause Action Button
              GestureDetector(
                onTap: _isLoading
                    ? null
                    : (isPlaying ? _pause : _play),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: AppColors.tealPrimary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: AppColors.white,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              
              // Stop button
              if (_playerState != PlayerState.stopped)
                GestureDetector(
                  onTap: _stop,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.slateLight,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.stop_rounded,
                      color: AppColors.slateDark,
                      size: 20,
                    ),
                  ),
                ),
              
              // Playback Slider
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3.0,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.0),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 14.0),
                    activeTrackColor: AppColors.tealPrimary,
                    inactiveTrackColor: AppColors.slateLight,
                    thumbColor: AppColors.tealPrimary,
                  ),
                  child: Slider(
                    min: 0.0,
                    max: _duration.inMilliseconds.toDouble() > 0.0
                        ? _duration.inMilliseconds.toDouble()
                        : 1.0,
                    value: _position.inMilliseconds.toDouble() <= _duration.inMilliseconds.toDouble()
                        ? _position.inMilliseconds.toDouble()
                        : 0.0,
                    onChanged: (value) async {
                      final seekPosition = Duration(milliseconds: value.toInt());
                      await _audioPlayer.seek(seekPosition);
                    },
                  ),
                ),
              ),
              
              // Timer indicator
              Text(
                "$currentPositionStr / $totalDurationStr",
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
