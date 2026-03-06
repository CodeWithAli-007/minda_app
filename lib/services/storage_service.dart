import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart' as pdfx;
import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../models/pdf_document.dart';
import '../models/activity.dart';
import '../models/user_data.dart';
import '../models/user_credentials.dart';

class StorageService {
  static const String pdfDocumentsBox = 'pdf_documents';
  static const String activitiesBox = 'activities';
  static const String userDataBox = 'user_data';
  static const String userCredentialsBox = 'user_credentials';
  static const String authBox = 'auth';
  static const String preferencesBox = 'preferences';
  static const String themeModeKey = 'theme_mode';

  // Initialize Hive
  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(PdfDocumentAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ActivityAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(ActivityTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(UserDataAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(UserCredentialsAdapter());
    }

    // Open boxes
    await Hive.openBox<PdfDocument>(pdfDocumentsBox);
    await Hive.openBox<Activity>(activitiesBox);
    await Hive.openBox<UserData>(userDataBox);
    await Hive.openBox<UserCredentials>(userCredentialsBox);
    await Hive.openBox(authBox);
    await Hive.openBox(preferencesBox);
    await Hive.openBox('notes');
  }

  // Theme mode (light / dark)
  static Box get _preferencesBox => Hive.box(preferencesBox);

  static ThemeMode getThemeMode() {
    final value = _preferencesBox.get(themeModeKey, defaultValue: 'light') as String;
    switch (value) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      default:
        return ThemeMode.light;
    }
  }

  static Future<void> setThemeMode(ThemeMode mode) async {
    final value = mode == ThemeMode.dark ? 'dark' : 'light';
    await _preferencesBox.put(themeModeKey, value);
  }

  // Helper method to hash password (simple hash for demo - use proper hashing in production)
  static String _hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  // PDF Documents methods
  static Box<PdfDocument> get _pdfDocumentsBox =>
      Hive.box<PdfDocument>(pdfDocumentsBox);

  static Future<void> savePdfDocument(PdfDocument document) async {
    await _pdfDocumentsBox.put(document.id, document);
  }

  static List<PdfDocument> getAllPdfDocuments() {
    return _pdfDocumentsBox.values.toList()
      ..sort((a, b) {
        final aTime = a.lastReadAt ?? DateTime(1970);
        final bTime = b.lastReadAt ?? DateTime(1970);
        return bTime.compareTo(aTime);
      });
  }

  static List<PdfDocument> getContinueReadingDocuments({int limit = 10}) {
    final documents = getAllPdfDocuments()
        .where((doc) => doc.progress > 0 && doc.progress < 1.0)
        .toList();
    return documents.take(limit).toList();
  }

  static PdfDocument? getPdfDocument(String id) {
    return _pdfDocumentsBox.get(id);
  }

  static Future<void> deletePdfDocument(String id) async {
    final doc = _pdfDocumentsBox.get(id);
    if (doc != null && doc.filePath != null) {
      final file = File(doc.filePath!);
      if (await file.exists()) await file.delete();
    }
    await _pdfDocumentsBox.delete(id);
  }

  /// Import a PDF from a file path into the app's documents directory and save metadata.
  /// Only PDF files are supported; returns null for non-PDF paths.
  static Future<PdfDocument?> importPdfDocument(String sourcePath) async {
    try {
      final fileName = sourcePath.split(Platform.pathSeparator).last;
      final ext = fileName.split('.').last.toLowerCase();
      if (ext != 'pdf') return null;

      final dir = await getApplicationDocumentsDirectory();
      final docsDir = Directory('${dir.path}/documents');
      if (!await docsDir.exists()) await docsDir.create(recursive: true);
      final destPath = '${docsDir.path}/$fileName';
      await File(sourcePath).copy(destPath);

      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final thumbnailPath = await _generatePdfThumbnail(destPath, id, dir.path) ?? '';

      final doc = PdfDocument(
        id: id,
        title: fileName,
        imageUrl: thumbnailPath,
        filePath: destPath,
        progress: 0.0,
        lastReadAt: DateTime.now(),
      );
      await savePdfDocument(doc);
      return doc;
    } catch (_) {
      return null;
    }
  }

  /// Generate a thumbnail of the first page of a PDF file.
  static Future<String?> _generatePdfThumbnail(
      String pdfPath, String docId, String appDir) async {
    try {
      final thumbDir = Directory('$appDir/thumbnails');
      if (!await thumbDir.exists()) await thumbDir.create(recursive: true);
      final thumbPath = '${thumbDir.path}/$docId.png';

      final document = await pdfx.PdfDocument.openFile(pdfPath);
      final page = await document.getPage(1);
      final pageImage = await page.render(
        width: page.width * 2,
        height: page.height * 2,
        format: pdfx.PdfPageImageFormat.png,
      );
      await page.close();
      await document.close();

      if (pageImage != null) {
        final Uint8List bytes = pageImage.bytes;
        await File(thumbPath).writeAsBytes(bytes);
        return thumbPath;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Generate missing thumbnails for existing PDF documents.
  static Future<void> generateMissingThumbnails() async {
    final dir = await getApplicationDocumentsDirectory();
    final docs = getAllPdfDocuments();
    for (final doc in docs) {
      if (doc.imageUrl.isEmpty || !File(doc.imageUrl).existsSync()) {
        if (doc.filePath != null &&
            File(doc.filePath!).existsSync() &&
            doc.title.toLowerCase().endsWith('.pdf')) {
          final thumb =
              await _generatePdfThumbnail(doc.filePath!, doc.id, dir.path);
          if (thumb != null) {
            doc.imageUrl = thumb;
            await doc.save();
          }
        }
      }
    }
  }

  static Future<void> updatePdfProgress(
    String id, double progress, {int? currentPage, int? totalPages}) async {
    final document = _pdfDocumentsBox.get(id);
    if (document != null) {
      document.progress = progress;
      document.lastReadAt = DateTime.now();
      if (currentPage != null) document.lastPage = currentPage;
      if (totalPages != null) document.pageCount = totalPages;
      await document.save();
    }
  }

  // Activities methods
  static Box<Activity> get _activitiesBox => Hive.box<Activity>(activitiesBox);

  static Future<void> saveActivity(Activity activity) async {
    await _activitiesBox.put(activity.id, activity);
  }

  static List<Activity> getAllActivities({int limit = 50}) {
    final activities = _activitiesBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return activities.take(limit).toList();
  }

  static List<Activity> getRecentActivities({int limit = 10}) {
    return getAllActivities(limit: limit);
  }

  static Future<void> deleteActivity(String id) async {
    await _activitiesBox.delete(id);
  }

  static Future<void> clearAllActivities() async {
    await _activitiesBox.clear();
  }

  // User Data methods
  static Box<UserData> get _userDataBox => Hive.box<UserData>(userDataBox);
  static Box<UserCredentials> get _userCredentialsBox =>
      Hive.box<UserCredentials>(userCredentialsBox);
  static Box get _authBox => Hive.box(authBox);
  static const String currentUserKey = 'current_user';
  static const String isLoggedInKey = 'is_logged_in';

  static Future<void> saveUserData(UserData userData) async {
    await _userDataBox.put(currentUserKey, userData);
  }

  static UserData? getCurrentUser() {
    return _userDataBox.get(currentUserKey);
  }

  /// Update current user profile (name, email, optional avatar path). If email changes, credentials are updated.
  static Future<bool> updateUserProfile({
    required String name,
    required String email,
    String? avatarPath,
  }) async {
    final user = getCurrentUser();
    if (user == null) return false;
    final emailLower = email.trim().toLowerCase();
    final nameTrimmed = name.trim();
    if (nameTrimmed.isEmpty || emailLower.isEmpty) return false;

    final oldEmail = user.email.toLowerCase();
    if (oldEmail != emailLower) {
      final cred = _userCredentialsBox.get(oldEmail);
      if (cred != null) {
        await _userCredentialsBox.delete(oldEmail);
        final newCred = UserCredentials(
          email: emailLower,
          passwordHash: cred.passwordHash,
          userId: cred.userId,
          createdAt: cred.createdAt,
        );
        await _userCredentialsBox.put(emailLower, newCred);
      }
    }

    user.name = nameTrimmed;
    user.email = emailLower;
    if (avatarPath != null) user.avatarUrl = avatarPath;
    await user.save();
    await saveUserData(user);
    return true;
  }

  /// Change password for current user. Returns true if successful.
  static Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = getCurrentUser();
    if (user == null) return false;
    final emailLower = user.email.toLowerCase();
    final cred = _userCredentialsBox.get(emailLower);
    if (cred == null) return false;

    final currentHash = _hashPassword(currentPassword);
    if (currentHash != cred.passwordHash) return false;

    final newHash = _hashPassword(newPassword);
    cred.passwordHash = newHash;
    await cred.save();
    if (user.passwordHash != null) {
      user.passwordHash = newHash;
      await user.save();
      await saveUserData(user);
    }
    return true;
  }

  /// Copy picked image to app directory and return the new path for avatar storage.
  static Future<String?> saveAvatarFile(String sourcePath) async {
    try {
      final user = getCurrentUser();
      if (user == null) return null;
      final dir = await getApplicationDocumentsDirectory();
      final avatarDir = Directory('${dir.path}/avatars');
      if (!await avatarDir.exists()) await avatarDir.create(recursive: true);
      final ext = sourcePath.split('.').last;
      final destPath = '${avatarDir.path}/avatar_${user.id}.${ext.length > 4 ? 'jpg' : ext}';
      await File(sourcePath).copy(destPath);
      return destPath;
    } catch (_) {
      return null;
    }
  }

  static Future<void> updateLastLogin() async {
    final user = getCurrentUser();
    if (user != null) {
      user.lastLoginAt = DateTime.now();
      await user.save();
    }
  }

  static Future<void> clearUserData() async {
    await _userDataBox.clear();
    await _userCredentialsBox.clear();
    await _authBox.put(isLoggedInKey, false);
  }

  // Authentication methods
  static Future<bool> registerUser({
    required String name,
    required String email,
    required String password,
    String? avatarUrl,
  }) async {
    try {
      // Check if user already exists
      final existingCredential = _userCredentialsBox.values
          .where((cred) => cred.email.toLowerCase() == email.toLowerCase())
          .firstOrNull;

      if (existingCredential != null) {
        return false; // User already exists
      }

      // Create user ID
      final userId = DateTime.now().millisecondsSinceEpoch.toString();

      // Hash password
      final passwordHash = _hashPassword(password);

      // Save credentials
      final credentials = UserCredentials(
        email: email.toLowerCase(),
        passwordHash: passwordHash,
        userId: userId,
        createdAt: DateTime.now(),
      );
      await _userCredentialsBox.put(email.toLowerCase(), credentials);

      // Save user data
      final userData = UserData(
        id: userId,
        name: name,
        email: email.toLowerCase(),
        avatarUrl: avatarUrl,
        createdAt: DateTime.now(),
        passwordHash: passwordHash,
      );
      await saveUserData(userData);

      // Set logged in
      await _authBox.put(isLoggedInKey, true);

      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      final emailLower = email.toLowerCase();
      final credentials = _userCredentialsBox.get(emailLower);

      if (credentials == null) {
        return false; // User not found
      }

      // Verify password
      final passwordHash = _hashPassword(password);
      if (credentials.passwordHash != passwordHash) {
        return false; // Invalid password
      }

      // Load user data
      final userData = _userDataBox.values
          .where((user) => user.id == credentials.userId)
          .firstOrNull;

      if (userData != null) {
        // Update last login
        userData.lastLoginAt = DateTime.now();
        await userData.save();
        await saveUserData(userData);
      } else {
        // Create user data if missing
        final newUserData = UserData(
          id: credentials.userId,
          name: email.split('@')[0],
          email: emailLower,
          createdAt: credentials.createdAt,
          lastLoginAt: DateTime.now(),
        );
        await saveUserData(newUserData);
      }

      // Set logged in
      await _authBox.put(isLoggedInKey, true);

      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<void> logout() async {
    await _authBox.put(isLoggedInKey, false);
    // Don't clear user data, just mark as logged out
  }

  static bool isLoggedIn() {
    return _authBox.get(isLoggedInKey, defaultValue: false) as bool;
  }

  static UserCredentials? getUserCredentials(String email) {
    return _userCredentialsBox.get(email.toLowerCase());
  }

  // Clear all data
  static Future<void> clearAllData() async {
    await _pdfDocumentsBox.clear();
    await _activitiesBox.clear();
    await _userDataBox.clear();
  }
}
