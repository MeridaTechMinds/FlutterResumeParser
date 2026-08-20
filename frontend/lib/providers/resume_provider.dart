import 'package:flutter/material.dart';
import '../models/resume.dart';
import '../services/api_service.dart';

class ResumeProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Resume> _resumes = [];
  bool _isLoading = false;
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String? _errorMessage;
  String _searchQuery = '';

  List<Resume> get resumes => _filteredResumes();
  List<Resume> get allResumes => _resumes;
  bool get isLoading => _isLoading;
  bool get isUploading => _isUploading;
  double get uploadProgress => _uploadProgress;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  List<Resume> _filteredResumes() {
    if (_searchQuery.trim().isEmpty) {
      return _resumes;
    }
    final q = _searchQuery.toLowerCase().trim();
    return _resumes.where((r) {
      return r.name.toLowerCase().contains(q) ||
          r.appliedRole.toLowerCase().contains(q) ||
          r.email.toLowerCase().contains(q) ||
          r.phone.toLowerCase().contains(q);
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Load all resumes from Django API
  Future<void> fetchResumes() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _resumes = await _apiService.fetchResumes();
    } catch (e) {
      _errorMessage = 'Failed to load resumes: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mode 1: Single PDF upload with live upload progress callback
  Future<Resume?> uploadResumeFile({
    required List<int> fileBytes,
    required String fileName,
  }) async {
    _isUploading = true;
    _uploadProgress = 0.0;
    _errorMessage = null;
    notifyListeners();

    try {
      final newResume = await _apiService.uploadResume(
        fileBytes: fileBytes,
        fileName: fileName,
        onSendProgress: (sent, total) {
          if (total > 0) {
            _uploadProgress = sent / total;
            notifyListeners();
          }
        },
      );

      _resumes.insert(0, newResume);
      _uploadProgress = 1.0;
      notifyListeners();
      return newResume;
    } catch (e) {
      _errorMessage = 'Upload failed: ${e.toString()}';
      return null;
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  /// Mode 2: Upload multiple PDF files simultaneously
  Future<List<Resume>> uploadMultipleResumes({
    required List<Map<String, dynamic>> files,
  }) async {
    _isUploading = true;
    _uploadProgress = 0.0;
    _errorMessage = null;
    notifyListeners();

    try {
      final createdList = await _apiService.uploadMultipleResumes(
        files: files,
        onSendProgress: (sent, total) {
          if (total > 0) {
            _uploadProgress = sent / total;
            notifyListeners();
          }
        },
      );

      for (var r in createdList.reversed) {
        _resumes.insert(0, r);
      }
      _uploadProgress = 1.0;
      notifyListeners();
      return createdList;
    } catch (e) {
      _errorMessage = 'Multiple upload failed: ${e.toString()}';
      return [];
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  /// Mode 3: Upload bulk ZIP archive containing PDF files
  Future<List<Resume>> uploadZipResume({
    required List<int> zipBytes,
    required String zipFileName,
  }) async {
    _isUploading = true;
    _uploadProgress = 0.0;
    _errorMessage = null;
    notifyListeners();

    try {
      final createdList = await _apiService.uploadZipResume(
        zipBytes: zipBytes,
        zipFileName: zipFileName,
        onSendProgress: (sent, total) {
          if (total > 0) {
            _uploadProgress = sent / total;
            notifyListeners();
          }
        },
      );

      for (var r in createdList.reversed) {
        _resumes.insert(0, r);
      }
      _uploadProgress = 1.0;
      notifyListeners();
      return createdList;
    } catch (e) {
      _errorMessage = 'ZIP upload failed: ${e.toString()}';
      return [];
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  /// Update metadata text fields
  Future<bool> updateResumeDetails({
    required String id,
    required String name,
    required String phone,
    required String email,
    required String appliedRole,
  }) async {
    try {
      final updated = await _apiService.updateResume(
        id: id,
        data: {
          'name': name,
          'phone': phone,
          'email': email,
          'applied_role': appliedRole,
        },
      );

      final index = _resumes.indexWhere((r) => r.id == id);
      if (index != -1) {
        _resumes[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = 'Update failed: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Replace current PDF with a new PDF (re-runs parser engine on backend)
  Future<bool> replaceResumePdfFile({
    required String id,
    required List<int> newFileBytes,
    required String newFileName,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final updated = await _apiService.updateResume(
        id: id,
        newFileBytes: newFileBytes,
        newFileName: newFileName,
      );

      final index = _resumes.indexWhere((r) => r.id == id);
      if (index != -1) {
        _resumes[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = 'File replacement failed: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Delete single resume
  Future<bool> deleteResumeById(String id) async {
    try {
      await _apiService.deleteResume(id);
      _resumes.removeWhere((r) => r.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Delete failed: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteResume(String id) => deleteResumeById(id);

  /// Bulk delete multiple resumes by IDs
  Future<bool> bulkDeleteResumes(List<String> ids) async {
    try {
      await _apiService.bulkDeleteResumes(ids);
      _resumes.removeWhere((r) => ids.contains(r.id));
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Bulk delete failed: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Export resumes as CSV
  Future<List<int>?> exportResumesCsv(List<String> ids) async {
    try {
      return await _apiService.exportResumesCsv(ids);
    } catch (e) {
      _errorMessage = 'Export CSV failed: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  /// Export resumes as Excel (.xlsx)
  Future<List<int>?> exportResumesExcel(List<String> ids) async {
    try {
      return await _apiService.exportResumesExcel(ids);
    } catch (e) {
      _errorMessage = 'Export Excel failed: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }
}
