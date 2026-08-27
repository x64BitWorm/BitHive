import 'dart:convert';

T deserialize<T>(String source, T Function(Map<String, dynamic>) fromJson) {
  return fromJson(jsonDecode(source));
}

String serialize<T>(T object, Map<String, dynamic> Function() toJson) {
  return jsonEncode(toJson());
}

