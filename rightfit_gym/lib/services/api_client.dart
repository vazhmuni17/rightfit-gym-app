import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform, SocketException;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';
import '../screens/customer/auth/login_screen.dart';
import 'api_config.dart';

class ApiClient {
  static const Duration _timeout = Duration(seconds: 30);

  static String get baseUrl {
    if (kIsWeb) {
      return ApiConfig.desktopBaseUrl;
    }

    try {
      if (Platform.isAndroid) {
        return ApiConfig.baseUrl;
      }

      return ApiConfig.desktopBaseUrl;
    } catch (_) {
      return ApiConfig.baseUrl;
    }
  }

  static Future<Map<String, String>> _headers({
    bool auth = true,
  }) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (!auth) {
      return headers;
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    debugPrint(
      'API authentication token available: '
          '${token != null && token.isNotEmpty}',
    );

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  static Future<dynamic> get(
      String endpoint, {
        bool auth = true,
      }) async {
    try {
      final response = await http
          .get(
        Uri.parse('$baseUrl$endpoint'),
        headers: await _headers(auth: auth),
      )
          .timeout(_timeout);

      return await _handleResponse(response);
    } on SocketException {
      throw 'Unable to connect to the backend. Check whether the server is running.';
    } on TimeoutException {
      throw 'The server took too long to respond. Please try again.';
    } on http.ClientException catch (error) {
      throw 'Network error: ${error.message}';
    }
  }

  static Future<dynamic> post(
      String endpoint,
      Map<String, dynamic> body, {
        bool auth = true,
      }) async {
    try {
      final response = await http
          .post(
        Uri.parse('$baseUrl$endpoint'),
        headers: await _headers(auth: auth),
        body: jsonEncode(body),
      )
          .timeout(_timeout);

      return await _handleResponse(response);
    } on SocketException {
      throw 'Unable to connect to the backend. Check whether the server is running.';
    } on TimeoutException {
      throw 'The server took too long to respond. Please try again.';
    } on http.ClientException catch (error) {
      throw 'Network error: ${error.message}';
    }
  }

  static Future<dynamic> put(
      String endpoint,
      Map<String, dynamic> body, {
        bool auth = true,
      }) async {
    try {
      final response = await http
          .put(
        Uri.parse('$baseUrl$endpoint'),
        headers: await _headers(auth: auth),
        body: jsonEncode(body),
      )
          .timeout(_timeout);

      return await _handleResponse(response);
    } on SocketException {
      throw 'Unable to connect to the backend. Check whether the server is running.';
    } on TimeoutException {
      throw 'The server took too long to respond. Please try again.';
    } on http.ClientException catch (error) {
      throw 'Network error: ${error.message}';
    }
  }

  static Future<dynamic> delete(
      String endpoint, {
        bool auth = true,
      }) async {
    try {
      final response = await http
          .delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: await _headers(auth: auth),
      )
          .timeout(_timeout);

      return await _handleResponse(response);
    } on SocketException {
      throw 'Unable to connect to the backend. Check whether the server is running.';
    } on TimeoutException {
      throw 'The server took too long to respond. Please try again.';
    } on http.ClientException catch (error) {
      throw 'Network error: ${error.message}';
    }
  }

  static Future<dynamic> upload(
    String endpoint,
    String filePath, {
    String fieldName = 'image',
    bool auth = true,
  }) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse('$baseUrl$endpoint'));
      request.headers.addAll(await _headers(auth: auth));
      request.files.add(await http.MultipartFile.fromPath(fieldName, filePath));

      final streamedResponse = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);

      return await _handleResponse(response);
    } on SocketException {
      throw 'Unable to connect to the backend.';
    } on TimeoutException {
      throw 'The server took too long to respond.';
    } catch (e) {
      throw 'Upload failed: $e';
    }
  }

  static Future<dynamic> _handleResponse(
      http.Response response,
      ) async {
    dynamic body;

    try {
      body = response.body.isEmpty
          ? null
          : jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      body = response.body;
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return body;
    }

    if (response.statusCode == 401) {
      await _clearExpiredSession();
      throw 'Your login session has expired. Please log in again.';
    }

    if (response.statusCode == 403) {
      final message = _extractMessage(body);
      // Only clear session if the message explicitly indicates a token problem
      if (_looksLikeAuthenticationError(message)) {
        await _clearExpiredSession();
        throw 'Your login session is invalid or expired. Please log in again.';
      }
      throw message ?? 'You do not have permission to access this feature.';
    }

    final message = _extractMessage(body);
    if (message != null && message.isNotEmpty) {
      throw message;
    }

    throw 'API Error ${response.statusCode}';
  }

  static String? _extractMessage(dynamic body) {
    if (body is Map) {
      final value = body['message'] ??
          body['error'] ??
          body['details'];

      if (value != null) {
        return value.toString();
      }
    }

    if (body is String && body.trim().isNotEmpty) {
      return body.trim();
    }

    return null;
  }

  static bool _looksLikeAuthenticationError(
      String? message,
      ) {
    if (message == null) {
      return false;
    }

    final normalized = message.toLowerCase();

    return normalized.contains('token') ||
        normalized.contains('jwt') ||
        normalized.contains('expired') ||
        normalized.contains('authentication') ||
        normalized.contains('unauthorized');
  }

  static Future<void> _clearExpiredSession() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('token');
    await prefs.remove('role');
    await prefs.remove('userId');
    await prefs.remove('user');

    // Automatically redirect to login screen
    final context = RightFitGymApp.navigatorKey.currentContext;
    if (context != null) {
      ScaffoldMessenger.of(context).clearSnackBars();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }
}
