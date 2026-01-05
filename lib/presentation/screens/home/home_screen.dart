import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/dimensions.dart';
import '../../../core/constants/text_styles.dart';
import '../../../core/widgets/podcast_card.dart';
import '../../../core/widgets/wave_animation.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);
  
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {},
        ),
        title: ShaderMask(
          shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
          child: Text(
            'PodcastAI',
            style: AppTextStyles.h3.copyWith(color: Colors.white),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingLarge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildGreeting(),
                const SizedBox(height: AppDimensions.marginLarge),
                _buildCreateNewSection(context),
                const SizedBox(height: AppDimensions.marginLarge),
                _buildInputMethods(context),
                const SizedBox(height: AppDimensions.marginXLarge),
                const Divider(),
                const SizedBox(height: AppDimensions.marginLarge),
                _buildRecentPodcasts(),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showInputMethodDialog(context),
        child: const Icon(Icons.add, size: 32),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }
  
  Widget _buildGreeting() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('👋 Hello!', style: AppTextStyles.h2),
        const SizedBox(height: 8),
        Text(
          'What would you like to create today?',
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textGray),
        ),
      ],
    );
  }
  
  Widget _buildCreateNewSection(BuildContext context) {
    return InkWell(
      onTap: () => _showInputMethodDialog(context),
      borderRadius: BorderRadius.circular(AppDimensions.radiusXXLarge),
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(AppDimensions.radiusXXLarge),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryPurple.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        padding: const EdgeInsets.all(AppDimensions.paddingXLarge),
        child: Column(
          children: [
            const Icon(Icons.mic, size: 64, color: Colors.white),
            const SizedBox(height: AppDimensions.marginMedium),
            Text(
              'Create New Podcast',
              style: AppTextStyles.h3.copyWith(color: Colors.white),
            ),
            const SizedBox(height: AppDimensions.marginMedium),
            const SizedBox(height: 60, child: WaveAnimation(color: Colors.white, height: 60)),
          ],
        ),
      ),
    );
  }
  
  Widget _buildInputMethods(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('▼ Choose Input Method', style: AppTextStyles.h4),
        const SizedBox(height: AppDimensions.marginMedium),
        Row(
          children: [
            Expanded(child: _buildMethodCard(context, icon: Icons.picture_as_pdf, label: 'PDF', route: '/input/pdf')),
            const SizedBox(width: AppDimensions.marginMedium),
            Expanded(child: _buildMethodCard(context, icon: Icons.image, label: 'Image', route: '/input/image')),
            const SizedBox(width: AppDimensions.marginMedium),
            Expanded(child: _buildMethodCard(context, icon: Icons.edit, label: 'Text', route: '/input/text')),
          ],
        ),
      ],
    );
  }
  
  Widget _buildMethodCard(BuildContext context, {required IconData icon, required String label, required String route}) {
    return Card(
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingLarge, horizontal: AppDimensions.paddingMedium),
          child: Column(
            children: [
              Icon(icon, size: 48, color: AppColors.primaryPurple),
              const SizedBox(height: AppDimensions.marginSmall),
              Text(label, style: AppTextStyles.label),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildRecentPodcasts() {
    final podcasts = [
      {'title': 'AI Fundamentals', 'duration': '5:23', 'timeAgo': '2 hours ago'},
      {'title': 'Flutter Development', 'duration': '8:15', 'timeAgo': 'Yesterday'},
      {'title': 'Machine Learning 101', 'duration': '12:45', 'timeAgo': '3 days ago'},
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('📚 Recent Podcasts', style: AppTextStyles.h4),
        const SizedBox(height: AppDimensions.marginMedium),
        ...podcasts.map((p) => PodcastCard(
          title: p['title']!,
          duration: p['duration']!,
          timeAgo: p['timeAgo']!,
          onPlay: () => Navigator.pushNamed(context, '/player'),
          onMore: () => _showPodcastOptions(context),
        )).toList(),
      ],
    );
  }
  
  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: (index) => setState(() => _selectedIndex = index),
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.library_books), label: 'Library'),
        BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Explore'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
      ],
    );
  }
  
  void _showInputMethodDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusXXLarge))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Choose Input Method', style: AppTextStyles.h3),
            const SizedBox(height: AppDimensions.marginLarge),
            ListTile(leading: const Icon(Icons.picture_as_pdf), title: const Text('Upload PDF'), onTap: () { Navigator.pop(context); Navigator.pushNamed(context, '/input/pdf'); }),
            ListTile(leading: const Icon(Icons.image), title: const Text('Upload Image'), onTap: () { Navigator.pop(context); Navigator.pushNamed(context, '/input/image'); }),
            ListTile(leading: const Icon(Icons.edit), title: const Text('Enter Text'), onTap: () { Navigator.pop(context); Navigator.pushNamed(context, '/input/text'); }),
            const SizedBox(height: AppDimensions.marginMedium),
          ],
        ),
      ),
    );
  }
  
  void _showPodcastOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusXXLarge))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.play_arrow), title: const Text('Play'), onTap: () { Navigator.pop(context); Navigator.pushNamed(context, '/player'); }),
            ListTile(leading: const Icon(Icons.share), title: const Text('Share'), onTap: () => Navigator.pop(context)),
            ListTile(leading: const Icon(Icons.download), title: const Text('Download'), onTap: () => Navigator.pop(context)),
            ListTile(leading: const Icon(Icons.delete, color: AppColors.error), title: const Text('Delete', style: TextStyle(color: AppColors.error)), onTap: () => Navigator.pop(context)),
            const SizedBox(height: AppDimensions.marginMedium),
          ],
        ),
      ),
    );
  }
}
