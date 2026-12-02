import 'dart:convert';
import 'dart:isolate';
import 'package:http/http.dart' as http;
import '../models/photo.dart';

/// Top-level function for parsing photos JSON string into `List<Photo>`.
/// Must be top-level or static so it can be cleanly executed inside Isolate.run().
List<Photo> parsePhotosJson(String responseBody) {
  final List<dynamic> jsonList = jsonDecode(responseBody) as List<dynamic>;
  return jsonList
      .map((item) => Photo.fromJson(item as Map<String, dynamic>))
      .toList();
}

class PhotoService {
  static const String photosUrl = 'https://jsonplaceholder.typicode.com/photos';

  /// Fetches the raw JSON string of 5,000 photos
  static Future<String> fetchPhotosRaw() async {
    final response = await http.get(Uri.parse(photosUrl));
    if (response.statusCode == 200) {
      return response.body;
    } else {
      throw Exception('Failed to load photos: HTTP ${response.statusCode}');
    }
  }

  /// Parses 5,000 photos on the MAIN isolate (blocks the UI thread)
  static List<Photo> parseOnMainThread(String responseBody) {
    return parsePhotosJson(responseBody);
  }

  /// Parses 5,000 photos in a separate background isolate using Isolate.run()
  /// Leaves the main UI thread at 60/120 FPS
  static Future<List<Photo>> parseWithIsolate(String responseBody) async {
    return await Isolate.run(() => parsePhotosJson(responseBody));
  }
}
