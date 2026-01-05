class PodcastModel {
  final String id;
  final String title;
  final String? subtitle;
  final String content;
  final String? audioPath;
  final int? duration;
  final DateTime createdAt;
  final String? thumbnailPath;
  final PodcastStatus status;
  final PodcastSettings settings;
  
  PodcastModel({
    required this.id,
    required this.title,
    this.subtitle,
    required this.content,
    this.audioPath,
    this.duration,
    required this.createdAt,
    this.thumbnailPath,
    this.status = PodcastStatus.draft,
    required this.settings,
  });
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'content': content,
      'audio_path': audioPath,
      'duration': duration,
      'created_at': createdAt.millisecondsSinceEpoch,
      'thumbnail_path': thumbnailPath,
      'status': status.toString(),
      'settings': settings.toJson(),
    };
  }
  
  factory PodcastModel.fromMap(Map<String, dynamic> map) {
    return PodcastModel(
      id: map['id'],
      title: map['title'],
      subtitle: map['subtitle'],
      content: map['content'],
      audioPath: map['audio_path'],
      duration: map['duration'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
      thumbnailPath: map['thumbnail_path'],
      status: PodcastStatus.values.firstWhere(
        (e) => e.toString() == map['status'],
        orElse: () => PodcastStatus.draft,
      ),
      settings: PodcastSettings.fromJson(map['settings']),
    );
  }
  
  PodcastModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? content,
    String? audioPath,
    int? duration,
    DateTime? createdAt,
    String? thumbnailPath,
    PodcastStatus? status,
    PodcastSettings? settings,
  }) {
    return PodcastModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      content: content ?? this.content,
      audioPath: audioPath ?? this.audioPath,
      duration: duration ?? this.duration,
      createdAt: createdAt ?? this.createdAt,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      status: status ?? this.status,
      settings: settings ?? this.settings,
    );
  }
  
  String get formattedDuration {
    if (duration == null) return '0:00';
    final minutes = duration! ~/ 60;
    final seconds = duration! % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
  
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    
    if (difference.inDays > 7) {
      return '${difference.inDays ~/ 7} weeks ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }
}

enum PodcastStatus {
  draft,
  processing,
  completed,
  failed,
}

class PodcastSettings {
  final SpeakerStyle speakerStyle;
  final VoiceGender voiceGender;
  final double speed;
  final String language;
  final DetailLevel detailLevel;
  
  PodcastSettings({
    this.speakerStyle = SpeakerStyle.dialog,
    this.voiceGender = VoiceGender.mixed,
    this.speed = 1.0,
    this.language = 'en',
    this.detailLevel = DetailLevel.medium,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'speaker_style': speakerStyle.toString(),
      'voice_gender': voiceGender.toString(),
      'speed': speed,
      'language': language,
      'detail_level': detailLevel.toString(),
    };
  }
  
  factory PodcastSettings.fromJson(Map<String, dynamic> json) {
    return PodcastSettings(
      speakerStyle: SpeakerStyle.values.firstWhere(
        (e) => e.toString() == json['speaker_style'],
        orElse: () => SpeakerStyle.dialog,
      ),
      voiceGender: VoiceGender.values.firstWhere(
        (e) => e.toString() == json['voice_gender'],
        orElse: () => VoiceGender.mixed,
      ),
      speed: json['speed'] ?? 1.0,
      language: json['language'] ?? 'en',
      detailLevel: DetailLevel.values.firstWhere(
        (e) => e.toString() == json['detail_level'],
        orElse: () => DetailLevel.medium,
      ),
    );
  }
}

enum SpeakerStyle {
  monologue,
  dialog,
  panel,
}

enum VoiceGender {
  male,
  female,
  mixed,
}

enum DetailLevel {
  low,
  medium,
  high,
}
