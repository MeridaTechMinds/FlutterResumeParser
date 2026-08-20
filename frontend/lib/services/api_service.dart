import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/resume.dart';

class ApiService {
  // Base API configuration
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8000/api';
    } else if (Platform.isAndroid) {
      return 'http://10.0.2.2:8000/api'; // Android Emulator loopback
    } else {
      return 'http://127.0.0.1:8000/api';
    }
  }

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 45),
      receiveTimeout: const Duration(seconds: 45),
      headers: {
        'Accept': 'application/json',
      },
    ),
  );

  /// GET /api/resumes/
  Future<List<Resume>> fetchResumes() async {
    try {
      final response = await _dio.get('/resumes/');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => Resume.fromJson(json)).toList();
      }
      throw Exception('Failed to load resumes (Status: ${response.statusCode})');
    } catch (e) {
      debugPrint('Error fetching resumes: $e');
      rethrow;
    }
  }

  /// GET /api/resumes/{id}/
  Future<Resume> getResume(String id) async {
    try {
      final response = await _dio.get('/resumes/$id/');
      if (response.statusCode == 200) {
        return Resume.fromJson(response.data);
      }
      throw Exception('Failed to get resume details');
    } catch (e) {
      debugPrint('Error getting resume $id: $e');
      rethrow;
    }
  }

  /// Mode 1: POST /api/resumes/ (Single PDF Upload)
  Future<Resume> uploadResume({
    required List<int> fileBytes,
    required String fileName,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          fileBytes,
          filename: fileName,
        ),
      });

      final response = await _dio.post(
        '/resumes/',
        data: formData,
        onSendProgress: onSendProgress,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (response.data is List) {
          return Resume.fromJson(response.data[0]);
        }
        return Resume.fromJson(response.data);
      }
      throw Exception('Failed to upload and parse resume');
    } catch (e) {
      debugPrint('Error uploading resume: $e');
      rethrow;
    }
  }

  /// Mode 2: POST /api/resumes/ (Multiple PDF Files Upload)
  Future<List<Resume>> uploadMultipleResumes({
    required List<Map<String, dynamic>> files,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      final multipartFiles = files.map((f) => MultipartFile.fromBytes(
        f['bytes'] as List<int>,
        filename: f['name'] as String,
      )).toList();

      final formData = FormData.fromMap({
        'files': multipartFiles,
      });

      final response = await _dio.post(
        '/resumes/',
        data: formData,
        onSendProgress: onSendProgress,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (response.data is List) {
          return (response.data as List).map((json) => Resume.fromJson(json)).toList();
        } else {
          return [Resume.fromJson(response.data)];
        }
      }
      throw Exception('Failed to upload multiple resumes');
    } catch (e) {
      debugPrint('Error uploading multiple resumes: $e');
      rethrow;
    }
  }

  /// Mode 3: POST /api/resumes/ (Bulk ZIP Archive Upload)
  Future<List<Resume>> uploadZipResume({
    required List<int> zipBytes,
    required String zipFileName,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          zipBytes,
          filename: zipFileName,
        ),
      });

      final response = await _dio.post(
        '/resumes/',
        data: formData,
        onSendProgress: onSendProgress,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (response.data is List) {
          return (response.data as List).map((json) => Resume.fromJson(json)).toList();
        } else {
          return [Resume.fromJson(response.data)];
        }
      }
      throw Exception('Failed to upload and extract ZIP resumes');
    } catch (e) {
      debugPrint('Error uploading ZIP archive: $e');
      rethrow;
    }
  }

  /// PATCH /api/resumes/{id}/
  Future<Resume> updateResume({
    required String id,
    Map<String, dynamic>? data,
    List<int>? newFileBytes,
    String? newFileName,
  }) async {
    try {
      final map = <String, dynamic>{...data ?? {}};

      if (newFileBytes != null && newFileName != null) {
        map['file'] = MultipartFile.fromBytes(
          newFileBytes,
          filename: newFileName,
        );
      }

      final formData = FormData.fromMap(map);

      final response = await _dio.patch(
        '/resumes/$id/',
        data: formData,
      );

      if (response.statusCode == 200) {
        return Resume.fromJson(response.data);
      }
      throw Exception('Failed to update resume');
    } catch (e) {
      debugPrint('Error updating resume $id: $e');
      rethrow;
    }
  }

  /// DELETE /api/resumes/{id}/
  Future<void> deleteResume(String id) async {
    try {
      final response = await _dio.delete('/resumes/$id/');
      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to delete resume');
      }
    } catch (e) {
      debugPrint('Error deleting resume $id: $e');
      rethrow;
    }
  }

  /// POST /api/resumes/bulk_delete/ (Bulk Delete Resumes by IDs)
  Future<void> bulkDeleteResumes(List<String> ids) async {
    try {
      final response = await _dio.post(
        '/resumes/bulk_delete/',
        data: {'ids': ids},
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to bulk delete resumes');
      }
    } catch (e) {
      debugPrint('Error bulk deleting resumes: $e');
      rethrow;
    }
  }

  /// POST /api/resumes/export_csv/
  Future<List<int>?> exportResumesCsv(List<String> ids) async {
    try {
      final response = await _dio.post(
        '/resumes/export_csv/',
        data: {'ids': ids},
        options: Options(responseType: ResponseType.bytes),
      );
      if (response.statusCode == 200) {
        return List<int>.from(response.data);
      }
      return null;
    } catch (e) {
      debugPrint('Error exporting CSV: $e');
      return null;
    }
  }

  /// POST /api/resumes/export_excel/
  Future<List<int>?> exportResumesExcel(List<String> ids) async {
    try {
      final response = await _dio.post(
        '/resumes/export_excel/',
        data: {'ids': ids},
        options: Options(responseType: ResponseType.bytes),
      );
      if (response.statusCode == 200) {
        return List<int>.from(response.data);
      }
      return null;
    } catch (e) {
      debugPrint('Error exporting Excel: $e');
      return null;
    }
  }
}
