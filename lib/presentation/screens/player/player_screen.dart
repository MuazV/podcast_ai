import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/dimensions.dart';
import '../../../core/constants/text_styles.dart';
import '../../../core/widgets/wave_animation.dart';
import '../../../data/models/podcast_model.dart';

class PlayerScreen extends StatefulWidget {
  final String title;
  final String audioUrl;
  final Duration duration;
  final DetailLevel? detailLevel; // Optional: for speed control

  const PlayerScreen({
    Key? key,
    required this.title,
    required this.audioUrl,
    required this.duration,
    this.detailLevel,
  }) : super(key: key);

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen>
    with SingleTickerProviderStateMixin {
  late final AudioPlayer _audioPlayer;
  late AnimationController _waveController;
  bool _isLoading = true;
  double _currentSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    
    // Set initial speed based on DetailLevel
    _currentSpeed = _getSpeedFromDetailLevel(widget.detailLevel);
    
    _initPlayer();
  }

  double _getSpeedFromDetailLevel(DetailLevel? level) {
    if (level == null) return 1.0;
    switch (level) {
      case DetailLevel.low:
        return 1.2; // Fast reading
      case DetailLevel.medium:
        return 1.0; // Normal reading
      case DetailLevel.high:
        return 0.85; // Slow, detailed reading
    }
  }

  Future<void> _initPlayer() async {
    try {
      print('🎵 Loading audio: ${widget.audioUrl}');
      
      await _audioPlayer.setFilePath(widget.audioUrl);
      
      // Set playback speed based on DetailLevel
      await _audioPlayer.setSpeed(_currentSpeed);
      
      print('✅ Audio loaded! Duration: ${_audioPlayer.duration}');
      print('🎚️ Playback speed: ${_currentSpeed}x');
      
      setState(() {
        _isLoading = false;
      });
      
      _audioPlayer.playerStateStream.listen((state) {
        if (mounted) setState(() {});
      });
      
      _audioPlayer.positionStream.listen((position) {
        if (mounted) setState(() {});
      });
      
    } catch (e) {
      print('❌ Error loading audio: $e');
      setState(() {
        _isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load audio: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _waveController.dispose();
    super.dispose();
  }

  void _togglePlayPause() async {
    if (_audioPlayer.playing) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play();
    }
  }

  void _changeSpeed() async {
    // Cycle through speeds: 1.0x → 1.2x → 1.5x → 0.8x → 1.0x
    double newSpeed;
    if (_currentSpeed == 1.0) {
      newSpeed = 1.2;
    } else if (_currentSpeed == 1.2) {
      newSpeed = 1.5;
    } else if (_currentSpeed == 1.5) {
      newSpeed = 0.8;
    } else {
      newSpeed = 1.0;
    }
    
    setState(() {
      _currentSpeed = newSpeed;
    });
    
    await _audioPlayer.setSpeed(_currentSpeed);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Playback speed: ${_currentSpeed}x'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _seek(double value) {
    _audioPlayer.seek(Duration(milliseconds: value.toInt()));
  }

  void _skipForward() {
    final newPosition = _audioPlayer.position + const Duration(seconds: 15);
    final maxPosition = _audioPlayer.duration ?? widget.duration;
    _audioPlayer.seek(newPosition < maxPosition ? newPosition : maxPosition);
  }

  void _skipBackward() {
    final newPosition = _audioPlayer.position - const Duration(seconds: 15);
    _audioPlayer.seek(newPosition > Duration.zero ? newPosition : Duration.zero);
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final isPlaying = _audioPlayer.playing;
    final currentPosition = _audioPlayer.position;
    final totalDuration = _audioPlayer.duration ?? widget.duration;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primaryPurple,
              AppColors.primaryBlue,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    // Speed indicator
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_currentSpeed}x',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.more_vert, color: Colors.white),
                      onPressed: _showOptionsMenu,
                    ),
                  ],
                ),
              ),

              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(AppDimensions.paddingXLarge),
                        child: Column(
                          children: [
                            const SizedBox(height: AppDimensions.marginXLarge),

                            Container(
                              width: 280,
                              height: 280,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(AppDimensions.radiusXXLarge),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 30,
                                    offset: const Offset(0, 15),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(AppDimensions.radiusXXLarge),
                                child: Stack(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Colors.white.withOpacity(0.3),
                                            Colors.white.withOpacity(0.1),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.mic,
                                            size: 80,
                                            color: Colors.white.withOpacity(0.8),
                                          ),
                                          const SizedBox(height: AppDimensions.marginLarge),
                                          if (isPlaying)
                                            const SizedBox(
                                              width: 200,
                                              height: 60,
                                              child: WaveAnimation(
                                                color: Colors.white,
                                                height: 60,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: AppDimensions.marginXLarge),

                            Text(
                              widget.title,
                              style: AppTextStyles.h2.copyWith(color: Colors.white),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),

                            const SizedBox(height: AppDimensions.marginSmall),

                            Text(
                              'AI Generated Podcast',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),

                            const SizedBox(height: AppDimensions.marginXLarge),

                            Column(
                              children: [
                                SliderTheme(
                                  data: SliderThemeData(
                                    trackHeight: 4,
                                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                                    activeTrackColor: Colors.white,
                                    inactiveTrackColor: Colors.white.withOpacity(0.3),
                                    thumbColor: Colors.white,
                                    overlayColor: Colors.white.withOpacity(0.2),
                                  ),
                                  child: Slider(
                                    value: currentPosition.inMilliseconds.toDouble().clamp(
                                      0.0,
                                      totalDuration.inMilliseconds.toDouble(),
                                    ),
                                    max: totalDuration.inMilliseconds.toDouble(),
                                    onChanged: _seek,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppDimensions.paddingLarge,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        _formatDuration(currentPosition),
                                        style: AppTextStyles.caption.copyWith(
                                          color: Colors.white.withOpacity(0.7),
                                        ),
                                      ),
                                      Text(
                                        _formatDuration(totalDuration),
                                        style: AppTextStyles.caption.copyWith(
                                          color: Colors.white.withOpacity(0.7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: AppDimensions.marginXLarge),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.replay_10),
                                  color: Colors.white,
                                  iconSize: 36,
                                  onPressed: _skipBackward,
                                ),
                                const SizedBox(width: AppDimensions.marginLarge),
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: 20,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: IconButton(
                                    icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                                    color: AppColors.primaryPurple,
                                    iconSize: 40,
                                    onPressed: _togglePlayPause,
                                  ),
                                ),
                                const SizedBox(width: AppDimensions.marginLarge),
                                IconButton(
                                  icon: const Icon(Icons.forward_10),
                                  color: Colors.white,
                                  iconSize: 36,
                                  onPressed: _skipForward,
                                ),
                              ],
                            ),

                            const SizedBox(height: AppDimensions.marginXLarge),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildActionButton(Icons.favorite_border, 'Like', () {}),
                                _buildActionButton(
                                  Icons.speed,
                                  '${_currentSpeed}x',
                                  _changeSpeed,
                                ),
                                _buildActionButton(Icons.download, 'Download', () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Download started!'),
                                      backgroundColor: AppColors.success,
                                    ),
                                  );
                                }),
                                _buildActionButton(Icons.share, 'Share', () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Share feature coming soon!')),
                                  );
                                }),
                              ],
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingSmall),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: Colors.white.withOpacity(0.8),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showOptionsMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXXLarge),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppDimensions.marginMedium),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textGray.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.speed),
              title: const Text('Playback Speed'),
              trailing: Text('${_currentSpeed}x'),
              onTap: () {
                Navigator.pop(context);
                _changeSpeed();
              },
            ),
            ListTile(
              leading: const Icon(Icons.playlist_add),
              title: const Text('Add to Playlist'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Added to playlist!')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Podcast Info'),
              onTap: () {
                Navigator.pop(context);
                _showPodcastInfo();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: AppColors.error),
              title: const Text('Delete', style: TextStyle(color: AppColors.error)),
              onTap: () {
                Navigator.pop(context);
                _confirmDelete();
              },
            ),
            const SizedBox(height: AppDimensions.marginMedium),
          ],
        ),
      ),
    );
  }

  void _showPodcastInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Podcast Info'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Title', widget.title),
            const SizedBox(height: 8),
            _buildInfoRow('Duration', _formatDuration(_audioPlayer.duration ?? widget.duration)),
            const SizedBox(height: 8),
            _buildInfoRow('Speed', '${_currentSpeed}x'),
            const SizedBox(height: 8),
            _buildInfoRow('Format', 'WAV'),
            const SizedBox(height: 8),
            _buildInfoRow('Source', 'Fal.ai Kokoro TTS'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            '$label:',
            style: AppTextStyles.caption.copyWith(color: AppColors.textGray),
          ),
        ),
        Expanded(
          child: Text(value, style: AppTextStyles.bodySmall),
        ),
      ],
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Podcast'),
        content: const Text('Are you sure you want to delete this podcast?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Podcast deleted'),
                  backgroundColor: AppColors.error,
                ),
              );
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}