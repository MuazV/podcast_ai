import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../data/models/podcast_model.dart';

class PodcastSettingsScreen extends StatefulWidget {
  final String title;
  final String content;

  const PodcastSettingsScreen({
    Key? key,
    required this.title,
    required this.content,
  }) : super(key: key);

  @override
  State<PodcastSettingsScreen> createState() => _PodcastSettingsScreenState();
}

class _PodcastSettingsScreenState extends State<PodcastSettingsScreen> {
  // ✅ Model enumlarına uygun defaultlar
  SpeakerStyle _speakerStyle = SpeakerStyle.dialog;
  VoiceGender _voiceGender = VoiceGender.female;
  DetailLevel _detailLevel = DetailLevel.medium;

  void _generatePodcast() {
    Navigator.pushNamed(
      context,
      '/processing',
      arguments: {
        'title': widget.title,
        'content': widget.content,
        'speakerStyle': _speakerStyle,
        'voiceGender': _voiceGender,
        'detailLevel': _detailLevel,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Podcast Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryPurple.withOpacity(0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.tune,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                          const SizedBox(height: AppDimensions.marginMedium),
                          Text(
                            'Customize Your Podcast',
                            style: AppTextStyles.h3,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppDimensions.marginSmall),
                          Text(
                            'Choose voice and style preferences',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textGray,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppDimensions.marginXLarge),

                    // Content Preview
                    _buildInfoCard(
                      icon: Icons.article,
                      title: 'Content',
                      subtitle: '${widget.content.length} characters',
                    ),

                    const SizedBox(height: AppDimensions.marginLarge),

                    // Speaker Style (✅ enum mapping düzeltildi)
                    Text(
                      '🎙️ Speaker Style',
                      style: AppTextStyles.h4,
                    ),
                    const SizedBox(height: AppDimensions.marginMedium),

                    _buildStyleOption(
                      SpeakerStyle.monologue,
                      'Monologue',
                      'Single speaker, focused narration',
                      Icons.record_voice_over,
                    ),
                    const SizedBox(height: AppDimensions.marginSmall),

                    _buildStyleOption(
                      SpeakerStyle.dialog,
                      'Dialog',
                      'Two speakers, conversational flow',
                      Icons.chat_bubble_outline,
                    ),
                    const SizedBox(height: AppDimensions.marginSmall),

                    _buildStyleOption(
                      SpeakerStyle.panel,
                      'Panel',
                      'Multiple speakers, discussion style',
                      Icons.groups,
                    ),

                    const SizedBox(height: AppDimensions.marginXLarge),

                    // Voice Gender
                    Text(
                      '🗣️ Voice Gender',
                      style: AppTextStyles.h4,
                    ),
                    const SizedBox(height: AppDimensions.marginMedium),
                    Row(
                      children: [
                        Expanded(
                          child: _buildGenderOption(
                            VoiceGender.male,
                            'Male',
                            Icons.face,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.marginMedium),
                        Expanded(
                          child: _buildGenderOption(
                            VoiceGender.female,
                            'Female',
                            Icons.face_3,
                          ),
                        ),
                      ],
                    ),

                    // İstersen Mixed de ekleyelim (modelde var)
                    const SizedBox(height: AppDimensions.marginMedium),
                    _buildGenderOption(
                      VoiceGender.mixed,
                      'Mixed',
                      Icons.people_alt_outlined,
                    ),

                    const SizedBox(height: AppDimensions.marginXLarge),

                    // Detail Level (✅ enum mapping düzeltildi)
                    Text(
                      '📊 Detail Level',
                      style: AppTextStyles.h4,
                    ),
                    const SizedBox(height: AppDimensions.marginMedium),

                    _buildDetailOption(
                      DetailLevel.low,
                      'Low',
                      'Quick summary',
                      '~2 min',
                    ),
                    const SizedBox(height: AppDimensions.marginSmall),

                    _buildDetailOption(
                      DetailLevel.medium,
                      'Medium',
                      'Balanced coverage',
                      '~5 min',
                    ),
                    const SizedBox(height: AppDimensions.marginSmall),

                    _buildDetailOption(
                      DetailLevel.high,
                      'High',
                      'In-depth analysis',
                      '~10 min',
                    ),

                    const SizedBox(height: AppDimensions.marginXLarge),
                  ],
                ),
              ),
            ),

            // Bottom Button
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingLarge),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: GradientButton(
                text: 'Generate Podcast',
                icon: Icons.auto_awesome,
                onPressed: _generatePodcast,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.primaryPurple.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(
          color: AppColors.primaryPurple.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryPurple),
          const SizedBox(width: AppDimensions.marginMedium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.label),
                Text(
                  subtitle,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textGray,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStyleOption(
    SpeakerStyle style,
    String title,
    String subtitle,
    IconData icon,
  ) {
    final isSelected = _speakerStyle == style;
    return InkWell(
      onTap: () => setState(() => _speakerStyle = style),
      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryPurple.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryPurple
                : AppColors.textGray.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryPurple
                    : AppColors.textGray.withOpacity(0.2),
                borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : AppColors.textGray,
              ),
            ),
            const SizedBox(width: AppDimensions.marginMedium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.label.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isSelected ? AppColors.primaryPurple : null,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textGray,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppColors.primaryPurple,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderOption(VoiceGender gender, String label, IconData icon) {
    final isSelected = _voiceGender == gender;
    return InkWell(
      onTap: () => setState(() => _voiceGender = gender),
      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.paddingLarge,
          horizontal: AppDimensions.paddingMedium,
        ),
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.primaryGradient : null,
          color: isSelected ? null : AppColors.textGray.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : AppColors.textGray.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 40,
              color: isSelected ? Colors.white : AppColors.textGray,
            ),
            const SizedBox(height: AppDimensions.marginSmall),
            Text(
              label,
              style: AppTextStyles.label.copyWith(
                color: isSelected ? Colors.white : AppColors.textGray,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailOption(
    DetailLevel level,
    String title,
    String subtitle,
    String duration,
  ) {
    final isSelected = _detailLevel == level;
    return InkWell(
      onTap: () => setState(() => _detailLevel = level),
      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryBlue.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryBlue
                : AppColors.textGray.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.label.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isSelected ? AppColors.primaryBlue : null,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textGray,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingSmall,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryBlue
                    : AppColors.textGray.withOpacity(0.2),
                borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
              ),
              child: Text(
                duration,
                style: AppTextStyles.caption.copyWith(
                  color: isSelected ? Colors.white : AppColors.textGray,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: AppDimensions.marginSmall),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppColors.primaryBlue,
              ),
          ],
        ),
      ),
    );
  }
}
