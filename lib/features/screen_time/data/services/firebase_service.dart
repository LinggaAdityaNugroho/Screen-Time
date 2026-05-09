import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_usage_model.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// =========================
  /// 🔐 CURRENT USER
  /// =========================

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// =========================
  /// 📝 REGISTER
  /// =========================

  Future<User?> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = result.user;

      if (user != null) {
        await user.updateDisplayName(name);

        await _db.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'name': name,
          'email': email,
          'role': 'user',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      return user;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.code);
    }
  }

  /// =========================
  /// 🔑 LOGIN
  /// =========================

  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return result.user;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.code);
    }
  }

  /// =========================
  /// 🚪 LOGOUT
  /// =========================

  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// =========================
  /// 🔄 RESET PASSWORD
  /// =========================

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw Exception(e.code);
    }
  }

  /// =========================
  /// 🔥 GET USER ROLE
  /// =========================

  Future<String> getUserRole() async {
    final user = currentUser;

    if (user == null) return 'user';

    final doc = await _db.collection('users').doc(user.uid).get();

    return doc.data()?['role'] ?? 'user';
  }

  /// =========================
  /// 📊 SYNC APP USAGE
  /// =========================

  Future<void> syncUsage(List<AppUsageModel> apps) async {
    final user = currentUser;

    if (user == null) return;

    final batch = _db.batch();

    for (final app in apps) {
      final docId = '${app.packageName}_${app.date}';

      final ref = _db
          .collection('users')
          .doc(user.uid)
          .collection('app_usage')
          .doc(docId);

      batch.set(ref, {
        'appName': app.appName,
        'packageName': app.packageName,
        'totalMinutes': app.totalMinutes,
        'openCount': app.openCount,
        'date': app.date,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }

    await batch.commit();
  }

  /// =========================
  /// 📱 GET APPS BY DATE
  /// =========================

  Future<List<AppUsageModel>> getAppsByDate(DateTime selectedDate) async {
    final user = currentUser;

    if (user == null) return [];

    final date =
        '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';

    final snapshot = await _db
        .collection('users')
        .doc(user.uid)
        .collection('app_usage')
        .where('date', isEqualTo: date)
        .get();

    final result = snapshot.docs
        .map((e) => AppUsageModel.fromMap(e.data()))
        .toList();

    /// 🔥 SORT DESC
    result.sort((a, b) => b.totalMinutes.compareTo(a.totalMinutes));

    return result;
  }

  /// =========================
  /// 📊 GET WEEKLY USAGE
  /// =========================

  Future<List<double>> getWeeklyUsage() async {
    final user = currentUser;

    if (user == null) return [];

    List<double> result = [];

    for (int i = 6; i >= 0; i--) {
      final day = DateTime.now().subtract(Duration(days: i));

      final date =
          '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

      final snapshot = await _db
          .collection('users')
          .doc(user.uid)
          .collection('app_usage')
          .where('date', isEqualTo: date)
          .get();

      int total = 0;

      for (final doc in snapshot.docs) {
        total += ((doc.data()['totalMinutes'] ?? 0) as num).toInt();
      }

      result.add(total.toDouble());
    }

    return result;
  }

  /// =========================
  /// 👑 ADMIN - GET ALL USERS
  /// =========================

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final snapshot = await _db.collection('users').get();

    return snapshot.docs.map((e) => e.data()).toList();
  }

  /// =========================
  /// 👑 ADMIN - GET USER APPS
  /// =========================

  Future<List<AppUsageModel>> getUserApps(
    String uid,
    DateTime selectedDate,
  ) async {
    final date =
        '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';

    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('app_usage')
        .where('date', isEqualTo: date)
        .get();

    final result = snapshot.docs
        .map((e) => AppUsageModel.fromMap(e.data()))
        .toList();

    result.sort((a, b) => b.totalMinutes.compareTo(a.totalMinutes));

    return result;
  }

  Future<List<double>> getAppWeeklyUsage(String packageName) async {
    final user = currentUser;

    if (user == null) return [];

    List<double> result = [];

    for (int i = 6; i >= 0; i--) {
      final day = DateTime.now().subtract(Duration(days: i));

      final date =
          '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

      final snapshot = await _db
          .collection('users')
          .doc(user.uid)
          .collection('app_usage')
          .where('date', isEqualTo: date)
          .where('packageName', isEqualTo: packageName)
          .get();

      int total = 0;

      for (final doc in snapshot.docs) {
        total += ((doc.data()['totalMinutes'] ?? 0) as num).toInt();
      }

      result.add(total.toDouble());
    }

    return result;
  }
}
