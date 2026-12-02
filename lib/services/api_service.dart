import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post.dart';

Future<List<Post>> fetchPosts({bool simulateError = false}) async {
  if (simulateError) {
    await Future.delayed(const Duration(milliseconds: 600));
    throw Exception('Simulated network error! Tap "Retry" below to recover.');
  }

  final response = await http.get(
    Uri.parse('https://jsonplaceholder.typicode.com/posts'),
  );

  if (response.statusCode == 200) {
    List<dynamic> body = jsonDecode(response.body);
    return body
        .map((dynamic item) => Post.fromJson(item as Map<String, dynamic>))
        .toList();
  } else {
    throw Exception('Failed to load posts (Status ${response.statusCode})');
  }
}
