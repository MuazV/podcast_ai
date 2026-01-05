import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/dimensions.dart';
import '../../../core/constants/text_styles.dart';
import '../../../core/widgets/gradient_button.dart';

class TextInputScreen extends StatefulWidget {
  const TextInputScreen({Key? key}) : super(key: key);
  
  @override
  State<TextInputScreen> createState() => _TextInputScreenState();
}

class _TextInputScreenState extends State<TextInputScreen> {
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  
  @override
  void dispose() {
    _textController.dispose();
    _titleController.dispose();
    super.dispose();
  }
  
  void _generatePodcast() {
    if (_textController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter some text'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    
    // Navigate to settings screen
    Navigator.pushNamed(
      context,
      '/podcast-settings',
      arguments: {
        'title': _titleController.text.isEmpty ? 'Untitled' : _titleController.text,
        'content': _textController.text,
      },
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enter Text'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon and Title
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
                        Icons.edit,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.marginMedium),
                    Text(
                      'Create Podcast from Text',
                      style: AppTextStyles.h3,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppDimensions.marginSmall),
                    Text(
                      'Enter your text and we\'ll convert it to a podcast',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textGray,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: AppDimensions.marginXLarge),
              
              // Title Input
              Text(
                'Podcast Title',
                style: AppTextStyles.label.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppDimensions.marginSmall),
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'Enter a title for your podcast',
                  prefixIcon: Icon(Icons.title),
                ),
                maxLength: 100,
              ),
              
              const SizedBox(height: AppDimensions.marginLarge),
              
              // Text Input
              Text(
                'Your Content',
                style: AppTextStyles.label.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppDimensions.marginSmall),
              TextField(
                controller: _textController,
                decoration: const InputDecoration(
                  hintText: 'Enter the text you want to convert to podcast...\n\nYou can paste articles, stories, notes, or any text content.',
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 200),
                    child: Icon(Icons.text_fields),
                  ),
                  alignLabelWithHint: true,
                ),
                maxLines: 12,
                minLines: 12,
                maxLength: 5000,
              ),
              
              const SizedBox(height: AppDimensions.marginSmall),
              
              // Character count info
              Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 16,
                    color: AppColors.info,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Recommended: 500-2000 characters for best results',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.info,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: AppDimensions.marginXLarge),
              
              // Quick Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _textController.clear();
                        _titleController.clear();
                      },
                      icon: const Icon(Icons.clear),
                      label: const Text('Clear'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppDimensions.paddingMedium,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimensions.marginMedium),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // Sample text
                        _titleController.text = 'AI and Future';
                        _textController.text = 
                          'Artificial Intelligence is transforming our world in unprecedented ways. '
                          'From healthcare to education, AI is making significant impacts. '
                          'Machine learning algorithms can now diagnose diseases, predict outcomes, '
                          'and even create art. As we move forward, the integration of AI into our '
                          'daily lives will only increase, bringing both opportunities and challenges.';
                      },
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Sample'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppDimensions.paddingMedium,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: AppDimensions.marginLarge),
              
              // Generate Button
              GradientButton(
                text: 'Generate Podcast',
                icon: Icons.mic,
                onPressed: _generatePodcast,
              ),
              
              const SizedBox(height: AppDimensions.marginMedium),
            ],
          ),
        ),
      ),
    );
  }
}