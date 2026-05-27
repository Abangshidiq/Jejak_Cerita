import 'package:firebase_database/firebase_database.dart';

class DatabaseService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  ///  USERS SECTION
  Future<void> saveUser({
    required String uid,
    required String name,
    required String email,
  }) async {
    await _db.child('users/$uid').set({
      "uid": uid,
      "name": name,
      "email": email,
      "createdAt": DateTime.now().toIso8601String(),
    });
  }

  // Ambil data user
  Future<Map?> getUser(String uid) async {
    DataSnapshot snapshot = await _db.child('users/$uid').get();
    return snapshot.value as Map?;
  }

  //  STORY SECTION
  Future<String> createStory({
    required String uid,
    required Map<String, dynamic> storyData,
  }) async {
    DatabaseReference ref = _db.child("stories").push();
    await ref.set({
      "storyId": ref.key,
      "userId": uid,
      ...storyData,
      "createdAt": DateTime.now().toIso8601String(),
    });

    return ref.key!; 
  }

  Future<void> updateStory({
    required String storyId,
    required Map<String, dynamic> storyData,
  }) async {
    await _db.child("stories/$storyId").update(storyData);
  }

  Future<void> deleteStory(String storyId) async {
    await _db.child("stories/$storyId").remove();
  }

  Future<List<Map<String, dynamic>>> getUserStories(String uid) async {
    DataSnapshot snapshot = await _db.child("stories").orderByChild("userId").equalTo(uid).get();

    List<Map<String, dynamic>> list = [];

    if (snapshot.value != null) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      data.forEach((key, value) {
        list.add(Map<String, dynamic>.from(value));
      });
    }

    return list;
  }

  Stream<List<Map<String, dynamic>>> streamUserStories(String uid) {
    return _db
        .child("stories")
        .orderByChild("userId")
        .equalTo(uid)
        .onValue
        .map((event) {
      final data = event.snapshot.value;

      if (data == null) return [];

      final map = Map<String, dynamic>.from(data as Map);

      return map.values.map((story) {
        return Map<String, dynamic>.from(story);
      }).toList();
    });
  }
}