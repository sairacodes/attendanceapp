import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/attendance_models.dart';

class FirebaseService {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get currentUserId => _auth.currentUser?.uid;
  User? get currentUser => _auth.currentUser;

  Stream<List<AttendanceRecord>> getAttendanceStream(
      {String? className, String? date}) {
    Query query = _database.child('attendance');

    if (className != null && className.isNotEmpty) {
      query = query.orderByChild('className').equalTo(className);
    }

    return query.onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];

      List<AttendanceRecord> records = [];
      data.forEach((key, value) {
        final record =
            AttendanceRecord.fromJson(key, value as Map<dynamic, dynamic>);
        if (date == null || date.isEmpty || record.date == date) {
          records.add(record);
        }
      });
      records.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return records;
    });
  }

  Future<void> addAttendance(AttendanceRecord record) async {
    if (currentUserId == null) {
      throw Exception('User not authenticated');
    }

    final newRef = _database.child('attendance').push();
    await newRef.set(record.toJson());
  }

  Future<void> updateAttendance(String id, Map<String, dynamic> updates) async {
    if (currentUserId == null) {
      throw Exception('User not authenticated');
    }

    await _database.child('attendance/$id').update(updates);
  }

  Future<void> deleteAttendance(String id) async {
    if (currentUserId == null) {
      throw Exception('User not authenticated');
    }

    await _database.child('attendance/$id').remove();
  }

  Future<List<String>> getClasses() async {
    final snapshot = await _database.child('classes').get();
    if (snapshot.value == null) {
      return [
        'Section Alpha',
        'Section Beta',
        'Section Gamma',
        'Section Delta'
      ];
    }

    final data = snapshot.value as Map<dynamic, dynamic>;
    return data.values.cast<String>().toList();
  }

  Future<List<String>> getStudents(String className) async {
    final snapshot = await _database.child('students/$className').get();
    if (snapshot.value == null) {
      switch (className) {
        case 'Section Alpha':
          return [
            'Saira Adil',
            'Laiba Adil',
            'Fatima Noor',
            'Manal Fatima',
            'Taqdees Zahra'
          ];
        case 'Section Beta':
          return [
            'Huda Khan',
            'Ayesha Khan',
            'Zainab Ali',
            'Sara Ahmed',
            'Mariam Hussain'
          ];
        case 'Section Gamma':
          return [
            'Hira Tariq',
            'Amina Raza',
            'Zoya Malik',
            'Omaira Siddiqui',
            'Nadia Javed'
          ];
        case 'Section Delta':
          return [
            'Maryam Khan',
            'Hania Khan',
            'Noor Fatima',
            'Zainab Sheikh',
            'Areeba Qureshi'
          ];
        default:
          return ['Saira Adil', 'Huda Khan', 'Nadia Javed'];
      }
    }

    final data = snapshot.value as Map<dynamic, dynamic>;
    return data.values.cast<String>().toList();
  }

  Future<UserCredential> signInAnonymously() async {
    return await _auth.signInAnonymously();
  }

  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await credential.user?.updateDisplayName(name);

    if (credential.user != null) {
      await _database.child('users/${credential.user!.uid}').set({
        'name': name,
        'email': email,
        'role': role,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });
    }

    return credential;
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  bool isSignedIn() {
    return _auth.currentUser != null;
  }

  String? get currentUserName => _auth.currentUser?.displayName;

  String? get currentUserEmail => _auth.currentUser?.email;

  Future<Map<String, int>> getAttendanceStats(
      String className, String date) async {
    final snapshot = await _database
        .child('attendance')
        .orderByChild('className')
        .equalTo(className)
        .get();

    if (snapshot.value == null) {
      return {'present': 0, 'absent': 0, 'late': 0};
    }

    final data = snapshot.value as Map<dynamic, dynamic>;
    int present = 0, absent = 0, late = 0;

    data.forEach((key, value) {
      final record = value as Map<dynamic, dynamic>;
      if (record['date'] == date) {
        switch (record['status']) {
          case 'present':
            present++;
            break;
          case 'absent':
            absent++;
            break;
          case 'late':
            late++;
            break;
        }
      }
    });

    return {'present': present, 'absent': absent, 'late': late};
  }
}
