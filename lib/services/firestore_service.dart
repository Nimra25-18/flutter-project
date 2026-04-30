import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser!.uid;

  // ─── USER ────────────────────────────────────────────────────────────────

  Future<void> saveUserData({
    required String name,
    required String email,
  }) async {
    await _db.collection("users").doc(uid).set({
      "name": name,
      "email": email,
      "mood": "",
      "moodEmoji": "",
      "time": "",
      "days": [],
      "minutesListened": 0,
      "coursesCompleted": 0,
      "streak": 0,
      "favorites": [],
      "downloads": [],
      "settings": {
        "pushNotifications": true,
        "dailyReminders": true,
        "darkMode": false,
        "allowDataAnalytics": true,
      },
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  // Get user data as a future (one-time fetch)
  Future<Map<String, dynamic>?> getUserDataOnce() async {
    final doc = await _db.collection("users").doc(uid).get();
    return doc.data();
  }

  // Stream user data (live updates)
  Stream<DocumentSnapshot<Map<String, dynamic>>> getUserData() {
    return _db.collection("users").doc(uid).snapshots();
  }

  // ─── PROFILE ─────────────────────────────────────────────────────────────

  Future<void> updateProfile({
    required String name,
    required String email,
    String? phone,
  }) async {
    await _db.collection("users").doc(uid).update({
      "name": name,
      "email": email,
      if (phone != null) "phone": phone,
    });
  }

  // ─── MOOD ────────────────────────────────────────────────────────────────

  // Saves the goal mood (from MoodScreen after signup)
  Future<void> saveMood(String mood) async {
    await _db.collection("users").doc(uid).update({
      "mood": mood,
    });
  }

  // Saves the daily emoji mood (from Home bottom sheet)
  Future<void> saveMoodEmoji(String emoji) async {
    await _db.collection("users").doc(uid).update({
      "moodEmoji": emoji,
    });
  }

  // ─── SCHEDULE ────────────────────────────────────────────────────────────

  Future<void> saveSchedule({
    required String time,
    required List<String> days,
  }) async {
    await _db.collection("users").doc(uid).update({
      "time": time,
      "days": days,
    });
  }

  // ─── FAVORITES ───────────────────────────────────────────────────────────

  Future<void> addFavorite(String courseTitle) async {
    await _db.collection("users").doc(uid).update({
      "favorites": FieldValue.arrayUnion([courseTitle]),
    });
  }

  Future<void> removeFavorite(String courseTitle) async {
    await _db.collection("users").doc(uid).update({
      "favorites": FieldValue.arrayRemove([courseTitle]),
    });
  }

  Future<List<String>> getFavorites() async {
    final data = await getUserDataOnce();
    final raw = data?["favorites"];
    if (raw is List) return raw.map((e) => e.toString()).toList();
    return [];
  }

  // ─── DOWNLOADS ───────────────────────────────────────────────────────────

  Future<void> addDownload(String courseTitle) async {
    await _db.collection("users").doc(uid).update({
      "downloads": FieldValue.arrayUnion([courseTitle]),
    });
  }

  Future<void> removeDownload(String courseTitle) async {
    await _db.collection("users").doc(uid).update({
      "downloads": FieldValue.arrayRemove([courseTitle]),
    });
  }

  Future<List<String>> getDownloads() async {
    final data = await getUserDataOnce();
    final raw = data?["downloads"];
    if (raw is List) return raw.map((e) => e.toString()).toList();
    return [];
  }

  // ─── SETTINGS ────────────────────────────────────────────────────────────

  Future<void> updateSettings(Map<String, bool> settings) async {
    await _db.collection("users").doc(uid).update({
      "settings": settings,
    });
  }

  Future<Map<String, bool>> getSettings() async {
    final data = await getUserDataOnce();
    final raw = data?["settings"];
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), v as bool));
    }
    return {
      "pushNotifications": true,
      "dailyReminders": true,
      "darkMode": false,
      "allowDataAnalytics": true,
    };
  }

  // ─── STATS ───────────────────────────────────────────────────────────────

  Future<void> incrementMinutesListened(int minutes) async {
    await _db.collection("users").doc(uid).update({
      "minutesListened": FieldValue.increment(minutes),
    });
  }

  Future<void> incrementCoursesCompleted() async {
    await _db.collection("users").doc(uid).update({
      "coursesCompleted": FieldValue.increment(1),
    });
  }

  Future<void> updateStreak(int streak) async {
    await _db.collection("users").doc(uid).update({
      "streak": streak,
    });
  }
}