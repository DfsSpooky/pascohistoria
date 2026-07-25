import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../../../../core/theme/app_colors.dart';

class VideoPresentationPlayer extends StatefulWidget {
  final String? videoUrl;
  final bool autoPlay;
  final bool startMuted;

  const VideoPresentationPlayer({
    super.key,
    this.videoUrl,
    this.autoPlay = false,
    this.startMuted = false,
  });

  @override
  State<VideoPresentationPlayer> createState() => _VideoPresentationPlayerState();
}

class _VideoPresentationPlayerState extends State<VideoPresentationPlayer> {
  VideoPlayerController? _videoController;
  YoutubePlayerController? _youtubeController;
  String? _youtubeVideoId;
  bool _isInitialized = false;
  bool _hasError = false;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  String? _extractYoutubeId(String url) {
    final regExp = RegExp(
      r'^.*(?:(?:youtu\.be\/|v\/|vi\/|u\/\w\/|embed\/|shorts\/)|(?:watch\?v=|\&v=))([^#\&\?]*).*',
      caseSensitive: false,
    );
    final match = regExp.firstMatch(url);
    if (match != null && match.groupCount >= 1) {
      final id = match.group(1);
      if (id != null && id.length == 11) {
        return id;
      }
    }
    return null;
  }

  Future<void> _initializePlayer() async {
    if (widget.videoUrl == null || widget.videoUrl!.isEmpty) return;

    final url = widget.videoUrl!.trim();
    _youtubeVideoId = _extractYoutubeId(url);

    if (_youtubeVideoId != null) {
      // Initialize YouTube Player
      try {
        _youtubeController = YoutubePlayerController.fromVideoId(
          videoId: _youtubeVideoId!,
          autoPlay: widget.autoPlay,
          params: YoutubePlayerParams(
            showControls: true,
            showFullscreenButton: true,
            mute: widget.startMuted,
            strictRelatedVideos: true,
          ),
        );
        if (mounted) {
          setState(() {
            _isInitialized = true;
            _hasError = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _hasError = true;
            _isInitialized = false;
          });
        }
      }
    } else {
      // Fallback to direct network video (.mp4)
      final uri = Uri.parse(url);
      _videoController = VideoPlayerController.networkUrl(uri);

      try {
        await _videoController!.initialize();
        if (widget.startMuted) {
          await _videoController!.setVolume(0.0);
        }
        if (widget.autoPlay) {
          await _videoController!.setLooping(true);
          await _videoController!.play();
        }
        if (mounted) {
          setState(() {
            _isInitialized = true;
            _hasError = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _hasError = true;
            _isInitialized = false;
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _youtubeController?.close();
    super.dispose();
  }

  void _togglePlay() {
    if (_videoController == null || !_isInitialized) return;
    setState(() {
      if (_videoController!.value.isPlaying) {
        _videoController!.pause();
      } else {
        _videoController!.play();
      }
    });
  }

  void _toggleMute() {
    if (_videoController == null || !_isInitialized) return;
    setState(() {
      _videoController!.setVolume(_videoController!.value.volume == 0 ? 1.0 : 0.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.videoUrl == null || widget.videoUrl!.isEmpty) {
      return const SizedBox.shrink();
    }

    if (_hasError) {
      return Container(
        height: 240,
        decoration: BoxDecoration(
          color: AppColors.slateMedium,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.slateLight),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.video_library_rounded, color: AppColors.textLight, size: 48),
              SizedBox(height: 12),
              Text(
                'No se pudo cargar el video de presentación.',
                style: TextStyle(color: AppColors.textLight, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized) {
      return Container(
        height: 240,
        decoration: BoxDecoration(
          color: AppColors.slateMedium,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.tealPrimary),
              SizedBox(height: 12),
              Text(
                'Preparando video...',
                style: TextStyle(color: AppColors.textLight, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }

    // Render YouTube Player if YouTube link
    if (_youtubeVideoId != null && _youtubeController != null) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.black,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.slateLight, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 16,
              offset: Offset(0, 8),
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: YoutubePlayer(
            controller: _youtubeController!,
            aspectRatio: 16 / 9,
          ),
        ),
      );
    }

    // Render Direct MP4 Player
    final isPlaying = _videoController!.value.isPlaying;
    final isMuted = _videoController!.value.volume == 0;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.black,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.slateLight, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 16,
              offset: Offset(0, 8),
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            alignment: Alignment.center,
            children: [
              AspectRatio(
                aspectRatio: _videoController!.value.aspectRatio,
                child: VideoPlayer(_videoController!),
              ),

              // Dim Overlay on hover or when paused
              AnimatedOpacity(
                opacity: (!isPlaying || _isHovered) ? 0.35 : 0.0,
                duration: const Duration(milliseconds: 250),
                child: Container(
                  color: AppColors.black,
                ),
              ),

              // Big Play/Pause Center Button
              AnimatedScale(
                scale: (!isPlaying || _isHovered) ? 1.0 : 0.8,
                duration: const Duration(milliseconds: 200),
                child: AnimatedOpacity(
                  opacity: (!isPlaying || _isHovered) ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: IconButton(
                    iconSize: 56,
                    icon: Icon(
                      isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_filled_rounded,
                      color: AppColors.white,
                    ),
                    onPressed: _togglePlay,
                  ),
                ),
              ),

              // Bottom Control Bar
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: AnimatedOpacity(
                  opacity: (!isPlaying || _isHovered) ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 250),
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Color(0xCC000000), Colors.transparent],
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        VideoProgressIndicator(
                          _videoController!,
                          allowScrubbing: true,
                          colors: const VideoProgressColors(
                            playedColor: AppColors.tealPrimary,
                            bufferedColor: Color(0x33FFFFFF),
                            backgroundColor: Color(0x22FFFFFF),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  constraints: const BoxConstraints(),
                                  padding: EdgeInsets.zero,
                                  icon: Icon(
                                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                    color: AppColors.white,
                                    size: 20,
                                  ),
                                  onPressed: _togglePlay,
                                ),
                                const SizedBox(width: 16),
                                IconButton(
                                  constraints: const BoxConstraints(),
                                  padding: EdgeInsets.zero,
                                  icon: Icon(
                                    isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                                    color: AppColors.white,
                                    size: 20,
                                  ),
                                  onPressed: _toggleMute,
                                ),
                              ],
                            ),
                            ValueListenableBuilder(
                              valueListenable: _videoController!,
                              builder: (context, VideoPlayerValue value, child) {
                                String format(Duration d) {
                                  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
                                  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
                                  return "$m:$s";
                                }
                                return Text(
                                  "${format(value.position)} / ${format(value.duration)}",
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
