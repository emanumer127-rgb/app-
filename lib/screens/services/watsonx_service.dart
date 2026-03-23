import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

/// Service to communicate with the WatsonX AI HuggingFace Gradio Space.
/// Uses the Gradio SSE v3 API protocol.
class WatsonxService {
  static const String _baseUrl =
      'https://pedrom2626-watsonx-ai-intelligent-document-analysis.hf.space';
  static const String _apiPrefix = '/gradio_api';

  /// Upload bytes to the Gradio server.
  static Future<Map<String, dynamic>> _uploadFile(
    Uint8List bytes,
    String fileName,
  ) async {
    try {
      final uploadUri = Uri.parse('$_baseUrl$_apiPrefix/upload');
      final uploadRequest = http.MultipartRequest('POST', uploadUri);

      uploadRequest.files.add(
        http.MultipartFile.fromBytes('files', bytes, filename: fileName),
      );

      debugPrint('[WatsonX] Uploading $fileName (${bytes.length} bytes)');

      final streamedResponse = await uploadRequest.send().timeout(
        const Duration(seconds: 60),
      );

      final uploadBody = await streamedResponse.stream.bytesToString();

      debugPrint('[WatsonX] Upload status: ${streamedResponse.statusCode}');
      debugPrint('[WatsonX] Upload response: $uploadBody');

      if (streamedResponse.statusCode != 200) {
        return {
          'success': false,
          'error':
              'Upload failed (${streamedResponse.statusCode}): $uploadBody',
        };
      }

      final uploadData = jsonDecode(uploadBody);

      // Gradio upload returns a list of file paths (strings)
      if (uploadData is List && uploadData.isNotEmpty) {
        final firstItem = uploadData[0];
        String filePath;
        if (firstItem is String) {
          filePath = firstItem;
        } else if (firstItem is Map) {
          filePath = firstItem['path']?.toString() ?? firstItem.toString();
        } else {
          filePath = firstItem.toString();
        }
        debugPrint('[WatsonX] Uploaded file path: $filePath');
        return {'success': true, 'path': filePath};
      }
      return {
        'success': false,
        'error': 'Upload response format unexpected: $uploadBody',
      };
    } catch (e) {
      debugPrint('[WatsonX] Upload exception: $e');
      return {'success': false, 'error': 'Upload exception: $e'};
    }
  }

  /// Call a Gradio API endpoint using the SSE v3 protocol with proper streaming.
  static Future<Map<String, dynamic>> _callGradioApi({
    required String apiName,
    required List<dynamic> data,
    int timeoutSeconds = 180,
  }) async {
    try {
      // Step 1: POST to queue the request
      final callUri = Uri.parse('$_baseUrl$_apiPrefix/call/$apiName');
      final callBody = jsonEncode({'data': data});

      debugPrint('[WatsonX] Calling API: $apiName');
      debugPrint('[WatsonX] Request body: $callBody');

      final callResponse = await http
          .post(
            callUri,
            headers: {'Content-Type': 'application/json'},
            body: callBody,
          )
          .timeout(Duration(seconds: timeoutSeconds));

      debugPrint('[WatsonX] Call status: ${callResponse.statusCode}');
      debugPrint('[WatsonX] Call response: ${callResponse.body}');

      if (callResponse.statusCode != 200) {
        return {
          'success': false,
          'error':
              'API call failed (${callResponse.statusCode}): ${callResponse.body}',
        };
      }

      final callResult = jsonDecode(callResponse.body);
      final eventId = callResult['event_id']?.toString();

      if (eventId == null) {
        return {
          'success': false,
          'error': 'No event_id in response: ${callResponse.body}',
        };
      }

      debugPrint('[WatsonX] Event ID: $eventId');

      // Step 2: Stream the SSE result using HttpClient for proper streaming
      final resultUri = Uri.parse(
        '$_baseUrl$_apiPrefix/call/$apiName/$eventId',
      );

      debugPrint('[WatsonX] Fetching SSE result from: $resultUri');

      // Use streaming request to properly handle SSE
      final client = http.Client();
      try {
        final request = http.Request('GET', resultUri);
        final streamedResponse = await client
            .send(request)
            .timeout(Duration(seconds: timeoutSeconds));

        debugPrint('[WatsonX] SSE status: ${streamedResponse.statusCode}');

        if (streamedResponse.statusCode != 200) {
          final errorBody = await streamedResponse.stream.bytesToString();
          return {
            'success': false,
            'error':
                'Result fetch failed (${streamedResponse.statusCode}): $errorBody',
          };
        }

        // Read the full SSE stream
        final body = await streamedResponse.stream.bytesToString().timeout(
          Duration(seconds: timeoutSeconds),
        );

        debugPrint('[WatsonX] SSE response body length: ${body.length}');
        debugPrint(
          '[WatsonX] SSE response (first 500 chars): ${body.substring(0, body.length > 500 ? 500 : body.length)}',
        );

        // Parse SSE response — look for event: complete + data: line
        return _parseSSEResponse(body);
      } finally {
        client.close();
      }
    } catch (e) {
      debugPrint('[WatsonX] Connection error: $e');
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  /// Parse SSE response to extract the final result.
  static Map<String, dynamic> _parseSSEResponse(String body) {
    final lines = body.split('\n');

    String? lastEventType;
    String? lastDataJson;

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();

      if (line.startsWith('event:')) {
        lastEventType = line.substring(6).trim();
      } else if (line.startsWith('data:') && lastEventType != null) {
        final jsonStr = line.substring(5).trim();
        if (jsonStr.isEmpty) continue;

        if (lastEventType == 'error') {
          debugPrint('[WatsonX] SSE error event: $jsonStr');
          return {'success': false, 'error': 'Server error: $jsonStr'};
        }

        if (lastEventType == 'complete') {
          lastDataJson = jsonStr;
          debugPrint(
            '[WatsonX] SSE complete event found: ${jsonStr.substring(0, jsonStr.length > 200 ? 200 : jsonStr.length)}',
          );
        }
      }
    }

    // Process the complete event data
    if (lastDataJson != null) {
      try {
        final parsed = jsonDecode(lastDataJson);
        if (parsed is Map && parsed.containsKey('data')) {
          final resultData = parsed['data'] as List<dynamic>;
          return {'success': true, 'data': resultData};
        } else if (parsed is List) {
          return {'success': true, 'data': parsed};
        } else if (parsed is String) {
          // Sometimes the AI returns just a string list in a string
          try {
            final innerParsed = jsonDecode(parsed);
            if (innerParsed is List) {
              return {'success': true, 'data': innerParsed};
            }
          } catch (_) {
            // Not nested JSON, just a plain string
          }
          return {
            'success': true,
            'data': [parsed],
          };
        }

        return {
          'success': false,
          'error': 'Unexpected AI data format. Data: $lastDataJson',
        };
      } catch (e) {
        return {
          'success': false,
          'error': 'AI Response Parse Error: $e\nData: $lastDataJson',
        };
      }
    }

    debugPrint('[WatsonX] No complete event found in SSE. Full body:\n$body');
    return {
      'success': false,
      'error':
          'No valid response found. The server may still be processing. Please try again.',
    };
  }

  static String _sanitizeText(String text) {
    if (text.isEmpty) return '';
    // Replace multiple newlines (with potential spaces in between) with maximum 2 newlines
    String clean = text.replaceAll(RegExp(r'(\s*\n){3,}'), '\n\n').trim();
    // Also remove cases where it's just spaces and newlines
    if (clean.replaceAll(RegExp(r'\s+'), '').isEmpty) return '';
    return clean;
  }

  /// Analyze a document — upload + extract + summarize + keywords.
  static Future<AnalysisResult> analyzeDocument(
    Uint8List bytes,
    String fileName,
  ) async {
    // Step 1: Upload
    debugPrint('[WatsonX] ===== Starting Document Analysis =====');
    final uploadResult = await _uploadFile(bytes, fileName);
    if (uploadResult['success'] != true) {
      return AnalysisResult.error(uploadResult['error'] ?? 'Upload failed');
    }

    final serverPath = uploadResult['path'] as String;

    // Step 2: Call analysis with correct Gradio FileData format
    debugPrint('[WatsonX] Calling run_analysis_flow with path: $serverPath');
    final result = await _callGradioApi(
      apiName: 'run_analysis_flow',
      data: [
        {
          'path': serverPath,
          'orig_name': fileName,
          'meta': {'_type': 'gradio.FileData'},
        },
      ],
      timeoutSeconds: 180,
    );

    if (result['success'] != true) {
      return AnalysisResult.error(result['error'] ?? 'Analysis failed');
    }

    final data = result['data'] as List;
    debugPrint('[WatsonX] Analysis returned ${data.length} fields');

    if (data.length < 4) {
      return AnalysisResult.error(
        'Incomplete response: only ${data.length} fields returned. Data: $data',
      );
    }

    // Capture raw fields
    final String rawText = data[0]?.toString() ?? '';
    final String rawSummary = data[1]?.toString() ?? '';
    final String rawTopics = data[2]?.toString() ?? '';
    final String rawClass = data[3]?.toString() ?? '';

    // Advanced Check: Is there any ACTUAL readable text?
    // Remove all whitespace and check if anything remains
    final bool hasNoText = rawText.replaceAll(RegExp(r'\s+'), '').isEmpty;

    // Check for "Insufficient text" or empty results
    if (rawSummary.toLowerCase().contains('insufficient text') ||
        (hasNoText && rawSummary.trim().isEmpty)) {
      debugPrint(
        '[WatsonX] Detected insufficient text or whitespace-only response',
      );
      return AnalysisResult.error(
        'We could not find enough readable text in this document/image. '
        'For images, please ensure the text is clear and high-resolution. '
        'For PDFs, digital versions work best.',
      );
    }

    final analysisResult = AnalysisResult(
      extractedText: _sanitizeText(rawText),
      summary: _sanitizeText(rawSummary),
      topics: _sanitizeText(rawTopics),
      classification: _sanitizeText(rawClass),
    );

    debugPrint('[WatsonX] ===== Analysis Complete (Sanitized) =====');
    return analysisResult;
  }

  /// Search for a snippet in the document.
  static Future<String> searchSnippet(
    String question,
    String documentText,
  ) async {
    debugPrint('[WatsonX] ===== Searching Snippet (Hybrid) =====');

    // AI Search First
    final result = await _callGradioApi(
      apiName: 'answer_question',
      data: [question, documentText],
      timeoutSeconds: 90,
    );

    String? aiResult;
    if (result['success'] == true) {
      final data = result['data'] as List;
      aiResult = data.isNotEmpty ? data[0]?.toString() : null;

      // If AI didn't find anything definitive, aiResult might be "The snippet was not found." or similar
      if (aiResult != null &&
          (aiResult.toLowerCase().contains('not found') ||
              aiResult.toLowerCase().contains('no information'))) {
        aiResult = null; // Trigger fallback
      }
    }

    // Professional Fallback: Precise Local Search
    // If AI fails or returns empty/vague response, we do a manual lookup
    if (aiResult == null || aiResult.trim().length < 5) {
      debugPrint(
        '[WatsonX] AI failed to find snippet. Falling back to Local Search.',
      );

      // Use the last word as the primary keyword for precise matching
      final String keyword = question
          .split(' ')
          .last
          .replaceAll(RegExp(r'[?!.]'), '')
          .trim();

      if (keyword.length > 2) {
        final int index = documentText.toLowerCase().indexOf(
          keyword.toLowerCase(),
        );

        if (index != -1) {
          // Extract a window of text around the keyword (approx 2 sentences)
          int start = (index - 100).clamp(0, documentText.length);
          int end = (index + 200).clamp(0, documentText.length);

          String snippet = documentText.substring(start, end);
          if (start > 0) snippet = '...$snippet';
          if (end < documentText.length) snippet = '$snippet...';

          return '[System Match] Found mentioning of "$keyword" in the document:\n\n$snippet';
        }
      }
    }

    return aiResult ??
        'No information found for "$question". Please try a different keyword.';
  }

  /// Smart AI Chat using Llama-3 RAG.
  static Future<String> smartChat(String question, String documentText) async {
    debugPrint('[WatsonX] ===== Smart Chat =====');
    // Validation: Only send if question and documentText are not empty/whitespace
    if (question.trim().isEmpty || documentText.trim().isEmpty) {
      debugPrint('[WatsonX] Blocked empty/whitespace input to smartChat');
      return 'Error: Please provide both a question and document text.';
    }
    final result = await _callGradioApi(
      apiName: 'smart_chat',
      data: [question, documentText],
      timeoutSeconds: 180,
    );

    if (result['success'] != true) {
      return 'Error: ${result['error'] ?? 'Chat failed'}';
    }

    final data = result['data'] as List;
    return data.isNotEmpty
        ? data[0]?.toString() ?? 'No response from AI.'
        : 'No response from AI.';
  }
}

/// Result model for document analysis
class AnalysisResult {
  final String extractedText;
  final String summary;
  final String topics;
  final String classification;
  final bool isError;
  final String? errorMessage;

  AnalysisResult({
    required this.extractedText,
    required this.summary,
    required this.topics,
    required this.classification,
    this.isError = false,
    this.errorMessage,
  });

  factory AnalysisResult.error(String message) {
    return AnalysisResult(
      extractedText: '',
      summary: '',
      topics: '',
      classification: '',
      isError: true,
      errorMessage: message,
    );
  }

  int get score {
    int s = 0;
    if (extractedText.isNotEmpty) s += 25;
    if (summary.isNotEmpty && !summary.contains('not available')) s += 25;
    if (topics.isNotEmpty) s += 25;
    if (classification.isNotEmpty) s += 25;
    return s;
  }
}
