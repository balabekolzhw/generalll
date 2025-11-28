import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Uuid _uuid = const Uuid();

  Future<String> uploadVideo(File videoFile, {
    required String courseId,
    required String lessonId,
    Function(double)? onProgress,
  }) async {
    try {
      final String fileName = '${_uuid.v4()}.mp4';
      final String path = 'courses/$courseId/lessons/$lessonId/$fileName';

      final Reference ref = _storage.ref().child(path);
      final UploadTask uploadTask = ref.putFile(videoFile);

      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;
        onProgress?.call(progress);
      });

      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      throw Exception('Ошибка при загрузке видео: $e');
    }
  }

  Future<String> uploadThumbnail(File imageFile, {
    required String courseId,
  }) async {
    try {
      final String fileName = '${_uuid.v4()}.jpg';
      final String path = 'courses/$courseId/thumbnail/$fileName';

      final Reference ref = _storage.ref().child(path);
      final UploadTask uploadTask = ref.putFile(imageFile);

      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      throw Exception('Ошибка при загрузке изображения: $e');
    }
  }

  Future<String> uploadProfilePhoto(File imageFile, String userId) async {
    try {
      final String fileName = '${_uuid.v4()}.jpg';
      final String path = 'users/$userId/profile/$fileName';

      final Reference ref = _storage.ref().child(path);
      final UploadTask uploadTask = ref.putFile(imageFile);

      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      throw Exception('Ошибка при загрузке фото профиля: $e');
    }
  }

  Future<void> deleteFile(String fileUrl) async {
    try {
      final Reference ref = _storage.refFromURL(fileUrl);
      await ref.delete();
    } catch (e) {
      throw Exception('Ошибка при удалении файла: $e');
    }
  }
}
