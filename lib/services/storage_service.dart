import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadStoryImage({
    required String userId,
    required String storyId,
    required File imageFile,
  }) async {
    final String fileName = DateTime.now().millisecondsSinceEpoch.toString();
    final Reference ref = _storage
        .ref()
        .child('stories')
        .child(userId)
        .child(storyId)
        .child('$fileName.jpg');

    final UploadTask uploadTask = ref.putFile(imageFile);
    final TaskSnapshot snapshot = await uploadTask;

    final String downloadUrl = await snapshot.ref.getDownloadURL();
    return downloadUrl;
  }

  Future<void> deleteStoryImage(String url) async {
    try {
      final Reference ref = _storage.refFromURL(url);
      await ref.delete();
    } catch (e) {
      print("Error deleting image: $e");
    }
  }

  Future<void> deleteAllStoryImages(String userId, String storyId) async {
    final Reference folderRef =
        _storage.ref().child('stories/$userId/$storyId');

    final ListResult files = await folderRef.listAll();

    for (var fileRef in files.items) {
      await fileRef.delete();
    }
  }
}