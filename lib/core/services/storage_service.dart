// lib/core/services/storage_service.dart
// Handles Supabase Storage: secure uploads, signed URLs, and image transforms

import 'dart:developer' as developer;
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageService {
  static final SupabaseClient _client = Supabase.instance.client;

  static const String _docsBucket = 'student-documents';
  static const String _avatarsBucket = 'avatars';

  // ── Document Upload ─────────────────────────────────────────

  /// Upload a document to the student-documents bucket
  /// Returns the public URL on success, null on failure
  static Future<String?> uploadDocument({
    required String studentId,
    required String docType,
    required List<int> fileBytes,
    required String mimeType,
    String? fileName,
  }) async {
    try {
      final ext = _extensionFor(mimeType);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path = '$studentId/${docType.replaceAll(' ', '_')}_$timestamp.$ext';

      await _client.storage.from(_docsBucket).uploadBinary(
        path,
        fileBytes as dynamic,
        fileOptions: FileOptions(
          contentType: mimeType,
          upsert: true,
        ),
      );

      // Get a signed URL (expires in 1 hour = 3600 seconds)
      final signedUrl = await _client.storage
          .from(_docsBucket)
          .createSignedUrl(path, 3600);
      return signedUrl;
    } catch (e) {
      developer.log('StorageService: uploadDocument error: $e');
      return null;
    }
  }

  /// Upload profile photo to the avatars bucket
  static Future<String?> uploadProfilePhoto({
    required String studentId,
    required List<int> imageBytes,
    String mimeType = 'image/jpeg',
  }) async {
    try {
      final path = '$studentId/avatar.jpg';
      await _client.storage.from(_avatarsBucket).uploadBinary(
        path,
        imageBytes as dynamic,
        fileOptions: FileOptions(contentType: mimeType, upsert: true),
      );
      // Profile photos are public
      return _client.storage.from(_avatarsBucket).getPublicUrl(path);
    } catch (e) {
      developer.log('StorageService: uploadProfilePhoto error: $e');
      return null;
    }
  }

  // ── Secure URLs ─────────────────────────────────────────────

  /// Create a signed URL for a private document (expires in seconds)
  static Future<String?> getSignedUrl(
    String path, {
    int expiresInSeconds = 3600,
  }) async {
    try {
      return await _client.storage
          .from(_docsBucket)
          .createSignedUrl(path, expiresInSeconds);
    } catch (e) {
      developer.log('StorageService: getSignedUrl error: $e');
      return null;
    }
  }

  /// Get a public URL for a document (only works for public buckets)
  static String getPublicUrl(String path, {String bucket = 'student-documents'}) {
    return _client.storage.from(bucket).getPublicUrl(path);
  }

  // ── Image Transform ─────────────────────────────────────────

  /// Get a transformed/resized image URL from Supabase Storage
  /// (Requires Supabase Pro / Image Transformation add-on)
  static String getTransformedImageUrl(
    String path, {
    int? width,
    int? height,
    String quality = '80',
    String format = 'webp',
    String bucket = 'avatars',
  }) {
    final base = _client.storage.from(bucket).getPublicUrl(path);
    final params = StringBuffer();
    if (width != null) params.write('&width=$width');
    if (height != null) params.write('&height=$height');
    params.write('&quality=$quality&format=$format');
    return '$base?transform=true${params.toString()}';
  }

  // ── Delete ───────────────────────────────────────────────────

  /// Delete a file from storage
  static Future<bool> deleteFile(String path,
      {String bucket = 'student-documents'}) async {
    try {
      await _client.storage.from(bucket).remove([path]);
      return true;
    } catch (e) {
      developer.log('StorageService: deleteFile error: $e');
      return false;
    }
  }

  // ── List Files ───────────────────────────────────────────────

  /// List all files for a student in the documents bucket
  static Future<List<FileObject>> listStudentFiles(String studentId) async {
    try {
      return await _client.storage.from(_docsBucket).list(path: studentId);
    } catch (e) {
      developer.log('StorageService: listFiles error: $e');
      return [];
    }
  }

  // ── Helper ────────────────────────────────────────────────────
  static String _extensionFor(String mimeType) {
    switch (mimeType) {
      case 'image/jpeg': return 'jpg';
      case 'image/png':  return 'png';
      case 'image/webp': return 'webp';
      case 'application/pdf': return 'pdf';
      default: return 'bin';
    }
  }
}
