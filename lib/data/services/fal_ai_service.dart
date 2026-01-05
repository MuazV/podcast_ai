import 'dart:io';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import '../models/podcast_model.dart';

class FalAiService {
  static final Dio _dio = Dio();
  
  // ✅ API KEY (Sizin key'iniz)
  static const String _apiKey = 'YOUR_FAL_AI_API_KEY_HERE';
  
  // Fal.ai API Base URL
  static const String _baseUrl = 'https://fal.run';
  
  // ✅ WORKING MODEL: Kokoro American-English TTS
  static const String _ttsModel = 'fal-ai/kokoro/american-english';
  
  /// Generate podcast audio from text
  static Future<String> generatePodcastFromText({
    required String text,
    required VoiceGender voiceGender,
    SpeakerStyle? speakerStyle,
  }) async {
    try {
      print('🎙️ Starting podcast generation...');
      print('📝 Text: ${text.length} chars');
      
      final dir = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final audioFile = File('${dir.path}/podcast_$timestamp.wav');
      
      final payload = {'text': text};
      
      print('📤 Sending to Kokoro...');
      
      final response = await _dio.post(
        '$_baseUrl/$_ttsModel',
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
        
        // Parse Kokoro response: {"audio": {"url": "..."}}
        if (data is Map) {
          if (data.containsKey('audio')) {
            final audio = data['audio'];
            if (audio is Map) {
              audioUrl = audio['url'] as String?;
            }
          }
        }
        
        if (audioUrl == null) {
          throw Exception('No audio URL');
        }
        
        print('🔗 URL: $audioUrl');
        print('⬇️ Downloading...');
        
        final audioResponse = await _dio.get<List<int>>(
          audioUrl,
          options: Options(responseType: ResponseType.bytes),
        );
        
        print('💾 Saving...');
        await audioFile.writeAsBytes(audioResponse.data!, flush: true);
        
        print('✅ Success: ${audioFile.path}');
        return audioFile.path;
      }
      throw Exception('API Error: ${response.statusCode}');
      
    } on DioException catch (e) {
      print('❌ Error: ${e.message}');
      if (e.response != null) {
        throw Exception('API Error (${e.response?.statusCode}): ${e.response?.data}');
      }
      throw Exception('Network Error: ${e.message}');
    } catch (e) {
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
    print('🎯 Advanced generation...');
    print('Style: $speakerStyle, Level: $detailLevel');
    
    final processed = _preprocessText(text, speakerStyle, detailLevel);
    print('📝 Processed: ${processed.length} chars');
    
    return await generatePodcastFromText(
      text: processed,
      voiceGender: voiceGender,
      speakerStyle: speakerStyle,
    );
  }
  
  /// Preprocess text
  static String _preprocessText(
    String text,
    SpeakerStyle style,
    DetailLevel detailLevel,
  ) {
    String processed = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    
    // Intro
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
    
    // Length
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
    
    // Trim
    if (processed.length > maxLength) {
      processed = processed.substring(0, maxLength);
      final lastPeriod = processed.lastIndexOf('.');
      if (lastPeriod > maxLength * 0.8) {
        processed = processed.substring(0, lastPeriod + 1);
      }
    }
    
    return intro + processed + ' Thank you for listening.';
  }
  
  /// Test connection
  static Future<bool> testConnection() async {
    try {
      print('🔌 Testing...');
      final response = await _dio.post(
        '$_baseUrl/$_ttsModel',
        data: {'text': 'Test'},
        options: Options(
          headers: {
            'Authorization': 'Key $_apiKey',
            'Content-Type': 'application/json',
          },
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      print('✅ Test: ${response.statusCode}');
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