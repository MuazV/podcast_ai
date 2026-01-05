import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/dimensions.dart';
import '../../../core/constants/text_styles.dart';
import '../../../core/widgets/wave_animation.dart';
import '../../../data/models/podcast_model.dart';
import '../../../data/services/fal_ai_service.dart';

class ProcessingScreen extends StatefulWidget {
  final String title;
  final String content;
  final SpeakerStyle speakerStyle;
  final VoiceGender voiceGender;
  final DetailLevel detailLevel;

  const ProcessingScreen({
    Key? key,
    required this.title,
    required this.content,
    required this.speakerStyle,
    required this.voiceGender,
    required this.detailLevel,
  }) : super(key: key);

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int _currentStep = 0;
  String? _errorMessage;
  bool _isGenerating = false;

  final List<String> _steps = const [
    'Analyzing content...',
    'Optimizing script...',
    'Generating audio with Fal.ai...',
    'Finalizing podcast...',
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _startProcessing();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _startProcessing() async {
    setState(() {
      _isGenerating = true;
      _currentStep = 0;
      _errorMessage = null;
    });

    try {
      // Step 1: Analyzing
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      setState(() => _currentStep = 1);

      // Step 2: Optimizing
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      setState(() => _currentStep = 2);

      // Step 3: Generating with Fal.ai (Real API call!)
      final audioPath = await FalAiService.generateAdvancedPodcast(
        text: widget.content,
        voiceGender: widget.voiceGender,
        speakerStyle: widget.speakerStyle,
        detailLevel: widget.detailLevel,
      );

      if (!mounted) return;
      setState(() => _currentStep = 3);

      // Step 4: Finalizing
      await Future.delayed(const Duration(milliseconds: 500));

      // Calculate duration
      final duration = FalAiService.estimateDuration(widget.content);

      // Navigate to player with real audio
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        '/player',
        arguments: {
          'title': widget.title.isEmpty ? 'Untitled Podcast' : widget.title,
          'audioUrl': audioPath,
          'duration': duration,
          'detailLevel': widget.detailLevel, // For speed control
        },
      );
    } catch (e) {
      // Handle errors
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isGenerating = false;
        });

        _showErrorDialog(e.toString());
      }
    }
  }

  void _showErrorDialog(String error) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: AppColors.error),
            SizedBox(width: 8),
            Text('Generation Failed'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Failed to generate podcast:',
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textGray,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingSmall),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 16, color: AppColors.info),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Please check your API key and internet connection',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.info,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to settings
            },
            child: const Text('Go Back'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              _startProcessing(); // Retry
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_currentStep + 1) / _steps.length;

    return WillPopScope(
      onWillPop: () async {
        final shouldPop = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Cancel Generation?'),
            content: const Text(
              'Are you sure you want to cancel podcast generation?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('No'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  'Yes',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
            ],
          ),
        );
        return shouldPop ?? false;
      },
      child: Scaffold(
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
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingXLarge),
              child: Column(
                children: [
                  // Close button
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () async {
                        final shouldPop = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Cancel Generation?'),
                            content: const Text(
                              'Are you sure you want to cancel?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('No'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Yes'),
                              ),
                            ],
                          ),
                        );

                        if (shouldPop == true && mounted) {
                          Navigator.pop(context);
                        }
                      },
                    ),
                  ),

                  const Spacer(),

                  // Animation
                  Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Rotating gradient border
                        RotationTransition(
                          turns: _controller,
                          child: Container(
                            width: 200,
                            height: 200,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: SweepGradient(
                                colors: [
                                  Colors.white,
                                  Colors.white.withOpacity(0.1),
                                  Colors.white,
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Inner circle
                        Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            color: AppColors.primaryPurple,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.auto_awesome,
                            size: 80,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppDimensions.marginXLarge),

                  // Title
                  Text(
                    'Creating Your Podcast',
                    style: AppTextStyles.h2.copyWith(
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: AppDimensions.marginMedium),

                  // Current step
                  Text(
                    _currentStep < _steps.length
                        ? _steps[_currentStep]
                        : 'Almost done...',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: Colors.white.withOpacity(0.8),
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: AppDimensions.marginXLarge),

                  // Progress bar
                  Column(
                    children: [
                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusLarge),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(Colors.white),
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.marginSmall),
                      Text(
                        '${(progress * 100).toInt()}%',
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppDimensions.marginXLarge),

                  // Wave animation
                  const SizedBox(
                    height: 60,
                    child: WaveAnimation(
                      color: Colors.white,
                      height: 60,
                    ),
                  ),

                  const SizedBox(height: AppDimensions.marginXLarge),

                  // Info cards
                  _buildInfoCard(
                    Icons.person,
                    _getGenderLabel(widget.voiceGender),
                  ),
                  const SizedBox(height: AppDimensions.marginSmall),
                  _buildInfoCard(
                    Icons.style,
                    _getStyleLabel(widget.speakerStyle),
                  ),
                  const SizedBox(height: AppDimensions.marginSmall),
                  _buildInfoCard(
                    Icons.access_time,
                    _getDetailLabel(widget.detailLevel),
                  ),

                  const Spacer(),

                  // Tip
                  Container(
                    padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusMedium),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.lightbulb_outline,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: AppDimensions.marginSmall),
                        Expanded(
                          child: Text(
                            'This usually takes 30-60 seconds',
                            style: AppTextStyles.caption.copyWith(
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: AppDimensions.paddingSmall,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  String _getGenderLabel(VoiceGender gender) {
    switch (gender) {
      case VoiceGender.male:
        return 'Male Voice';
      case VoiceGender.female:
        return 'Female Voice';
      case VoiceGender.mixed:
        return 'Mixed Voices';
    }
  }

  String _getStyleLabel(SpeakerStyle style) {
    switch (style) {
      case SpeakerStyle.monologue:
        return 'Monologue';
      case SpeakerStyle.dialog:
        return 'Dialog';
      case SpeakerStyle.panel:
        return 'Panel Discussion';
    }
  }

  String _getDetailLabel(DetailLevel level) {
    switch (level) {
      case DetailLevel.low:
        return 'Fast (1.2x)';
      case DetailLevel.medium:
        return 'Normal (1.0x)';
      case DetailLevel.high:
        return 'Slow (0.8x)';
    }
  }
}