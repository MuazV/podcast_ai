import 'dart:io';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/podcast_model.dart';

class FalAiService {
  static final Dio _dio = Dio();
  
  // ✅ API KEY from .env file
  static String get _apiKey => dotenv.env['FAL_API_KEY'] ?? '';
  
  // Fal.ai API Base URL
  static const String _baseUrl = 'https://fal.run';
  
  // 🏆 MODELS
  static const String _minimaxModel = 'fal-ai/minimax/speech-02-hd';
  
  /// Get voice ID for MiniMax based on gender
  static String _getMinimaxVoice(VoiceGender gender) {
    switch (gender) {
      case VoiceGender.male:
        return 'male-qn-qingse'; // Clear male voice
      case VoiceGender.female:
        return 'female-shaonv'; // Young female voice
      case VoiceGender.mixed:
        return 'female-shaonv'; // Default
    }
  }
  
  /// Generate podcast audio from text using MiniMax (HIGH QUALITY)
  static Future<String> generatePodcastFromText({
    required String text,
    required VoiceGender voiceGender,
    SpeakerStyle? speakerStyle,
  }) async {
    try {
      if (_apiKey.isEmpty) {
        throw Exception('API Key not found in .env file');
      }
      
      print('🎙️ Starting podcast generation with MiniMax...');
      print('📝 Text: ${text.length} chars');
      print('🎤 Voice Gender: $voiceGender');
      
      final dir = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final audioFile = File('${dir.path}/podcast_$timestamp.mp3');
      
      // Get appropriate voice
      final voiceId = _getMinimaxVoice(voiceGender);
      print('🔊 Using MiniMax voice: $voiceId');
      
      final payload = {
        'text': text,
        'voice_setting': {
          'voice_id': voiceId,
          'speed': 1.0,
          'vol': 1.0,
          'pitch': 0,
        },
        // ✅ FIX: MiniMax only accepts 'url' or 'hex', not 'mp3'
        'output_format': 'url',
      };
      
      print('📤 Sending to MiniMax Speech-02-HD...');
      
      final response = await _dio.post(
        '$_baseUrl/$_minimaxModel',
        data: payload,
        options: Options(
          headers: {
            'Authorization': 'Key $_apiKey',
            'Content-Type': 'application/json',
          },
          receiveTimeout: const Duration(minutes: 5),
        ),
      );
      
      print('📥 Response: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = response.data;
        String? audioUrl;
        
        // Parse MiniMax response
        if (data is Map) {
          // Try different response formats
          if (data.containsKey('audio_url')) {
            final audio = data['audio_url'];
            if (audio is Map) {
              audioUrl = audio['url'] as String?;
            } else if (audio is String) {
              audioUrl = audio;
            }
          } else if (data.containsKey('audio')) {
            final audio = data['audio'];
            if (audio is Map) {
              audioUrl = audio['url'] as String?;
            } else if (audio is String) {
              audioUrl = audio;
            }
          } else if (data.containsKey('url')) {
            audioUrl = data['url'] as String?;
          }
        }
        
        if (audioUrl == null) {
          print('❌ Response data: $data');
          throw Exception('No audio URL in response');
        }
        
        print('🔗 URL: $audioUrl');
        print('⬇️ Downloading audio...');
        
        final audioResponse = await _dio.get<List<int>>(
          audioUrl,
          options: Options(responseType: ResponseType.bytes),
        );
        
        print('💾 Saving as MP3...');
        await audioFile.writeAsBytes(audioResponse.data!, flush: true);
        
        print('✅ Success: ${audioFile.path}');
        return audioFile.path;
      }
      throw Exception('API Error: ${response.statusCode}');
      
    } on DioException catch (e) {
      print('❌ Dio Error: ${e.message}');
      if (e.response != null) {
        print('❌ Response: ${e.response?.data}');
        throw Exception('API Error (${e.response?.statusCode}): ${e.response?.data}');
      }
      throw Exception('Network Error: ${e.message}');
    } catch (e) {
      print('❌ Error: $e');
      throw Exception('Failed: $e');
    }
  }
  
  /// Generate with advanced options
  static Future<String> generateAdvancedPodcast({
    required String text,
    required VoiceGender voiceGender,
    required SpeakerStyle speakerStyle,
    required DetailLevel detailLevel,
  }) async {
    print('🎯 Advanced generation with MiniMax...');
    print('🎤 Gender: $voiceGender');
    print('🎭 Style: $speakerStyle');
    print('📊 Detail Level: $detailLevel');
    
    final processed = _preprocessText(text, speakerStyle, detailLevel);
    print('📝 Processed text: ${processed.length} chars');
    
    return await generatePodcastFromText(
      text: processed,
      voiceGender: voiceGender,
      speakerStyle: speakerStyle,
    );
  }
  
  /// Preprocess text based on style and detail level
  static String _preprocessText(
    String text,
    SpeakerStyle style,
    DetailLevel detailLevel,
  ) {
    String processed = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    
    // Add intro based on speaker style
    String intro = '';
    switch (style) {
      case SpeakerStyle.monologue:
        intro = 'Welcome to today\'s podcast. ';
        break;
      case SpeakerStyle.dialog:
        intro = 'Host: Welcome everyone. Today we have an interesting topic. ';
        break;
      case SpeakerStyle.panel:
        intro = 'Welcome to our panel discussion. ';
        break;
    }
    
    // Adjust length based on detail level
    int maxLength;
    switch (detailLevel) {
      case DetailLevel.low:
        maxLength = 500;
        break;
      case DetailLevel.medium:
        maxLength = 1500;
        break;
      case DetailLevel.high:
        maxLength = 5000;
        break;
    }
    
    // Trim if needed
    if (processed.length > maxLength) {
      processed = processed.substring(0, maxLength);
      final lastPeriod = processed.lastIndexOf('.');
      if (lastPeriod > maxLength * 0.8) {
        processed = processed.substring(0, lastPeriod + 1);
      }
    }
    
    // Add outro
    String outro = ' Thank you for listening.';
    
    return intro + processed + outro;
  }
  
  /// Test connection
  static Future<bool> testConnection() async {
    try {
      if (_apiKey.isEmpty) {
        print('❌ API Key not found in .env file');
        return false;
      }
      
      print('🔌 Testing MiniMax API connection...');
      final response = await _dio.post(
        '$_baseUrl/$_minimaxModel',
        data: {
          'text': 'Test',
          'voice_setting': {
            'voice_id': 'female-shaonv',
          },
          'output_format': 'url',
        },
        options: Options(
          headers: {
            'Authorization': 'Key $_apiKey',
            'Content-Type': 'application/json',
          },
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      print('✅ Test response: ${response.statusCode}');
      return response.statusCode == 200;
    } catch (e) {
      print('❌ Test failed: $e');
      return false;
    }
  }
  
  /// Estimate duration
  static Duration estimateDuration(String text) {
    final wordCount = (text.length / 5).ceil();
    final minutes = (wordCount / 150).ceil().clamp(1, 60);
    return Duration(minutes: minutes);
  }
}