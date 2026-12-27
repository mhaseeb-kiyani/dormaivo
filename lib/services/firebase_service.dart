import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models.dart';

/// Central Firebase Service managing Auth, Firestore Streams & Operations.
class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static User? get currentUser => _auth.currentUser;

  // Currently logged-in / registered user details in memory
  static String currentRegisteredName = '';
  static String currentRegisteredEmail = '';
  static String currentRegisteredPhone = '';
  static String currentRegisteredCourse = '';

  // ===========================================================================
  // AUTHENTICATION & USER PROFILE
  // ===========================================================================

  /// Signs up a new user (Student or Owner) and saves their profile in Firestore.
  static Future<UserCredential> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    currentRegisteredName = name.trim();
    currentRegisteredEmail = email.trim();

    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      // Save initial profile document in Firestore users collection
      await _db.collection('users').doc(cred.user!.uid).set({
        'name': name.trim(),
        'email': email.trim(),
        'role': role.name,
        'phone': '',
        'course': '',
        'businessName': '',
        'isVerified': true,
        'isBlocked': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return cred;
    } catch (e) {
      rethrow;
    }
  }

  /// Signs in an existing user with email and password and returns their actual registered role.
  static Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    currentRegisteredEmail = email.trim();
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      final doc = await _db.collection('users').doc(cred.user!.uid).get();
      if (doc.exists) {
        final data = doc.data();
        if (data != null) {
          currentRegisteredName = data['name'] ?? '';
          currentRegisteredPhone = data['phone'] ?? '';
          currentRegisteredCourse = data['course'] ?? '';
          return data['role'] as String?;
        }
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  /// Signs out the current user.
  static Future<void> signOut() async {
    currentRegisteredName = '';
    currentRegisteredEmail = '';
    currentRegisteredPhone = '';
    currentRegisteredCourse = '';
    await _auth.signOut();
  }

  /// Gets the current user's profile role from Firestore.
  static Future<String?> getCurrentUserRole() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _db.collection('users').doc(user.uid).get();
    return doc.data()?['role'] as String?;
  }

  /// Stream of current user's real profile data from Firestore.
  static Stream<DocumentSnapshot<Map<String, dynamic>>?> getCurrentUserProfileStream() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(null);
    return _db.collection('users').doc(user.uid).snapshots();
  }

  /// Updates current user's profile data in Firestore.
  static Future<void> updateUserProfile(Map<String, dynamic> data) async {
    if (data['name'] != null && (data['name'] as String).isNotEmpty) {
      currentRegisteredName = data['name'];
    }
    if (data['phone'] != null) currentRegisteredPhone = data['phone'];
    if (data['course'] != null) currentRegisteredCourse = data['course'];

    final user = _auth.currentUser;
    if (user == null) return;
    await _db.collection('users').doc(user.uid).set(data, SetOptions(merge: true));
  }

  // ===========================================================================
  // USERS MANAGEMENT (ADMIN FIRESTORE)
  // ===========================================================================

  /// Stream of all registered user documents from Cloud Firestore.
  static Stream<QuerySnapshot<Map<String, dynamic>>> getUsersStream() {
    return _db.collection('users').snapshots();
  }

  /// Admin blocks or unblocks a user in Cloud Firestore.
  static Future<void> toggleUserBlock(String docId, bool isBlocked) async {
    await _db.collection('users').doc(docId).update({'isBlocked': isBlocked});
  }

  /// Admin deletes a user document from Cloud Firestore.
  static Future<void> deleteUser(String docId) async {
    await _db.collection('users').doc(docId).delete();
  }

  // ===========================================================================
  // PROPERTIES (FIRESTORE)
  // ===========================================================================

  /// Stream of all properties from Firestore.
  static Stream<List<Property>> getPropertiesStream() {
    return _db.collection('properties').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Property(
          name: data['name'] ?? '',
          area: data['area'] ?? '',
          type: data['type'] ?? 'Hostel',
          rent: (data['rent'] as num?)?.toInt() ?? 0,
          facilities: List<String>.from(data['facilities'] ?? []),
          seats: (data['seats'] as num?)?.toInt() ?? 0,
          ownerName: data['ownerName'] ?? 'Owner',
          description: data['description'] ?? '',
          available: data['available'] ?? true,
          status: data['status'] ?? 'Pending',
          isSaved: data['isSaved'] ?? false,
          photos: List<String>.from(data['photos'] ?? const []),
        );
      }).toList();
    });
  }

  /// Updates a property's favorite/saved status in Cloud Firestore.
  static Future<void> togglePropertySaved(String propertyName, bool isSaved) async {
    final query = await _db.collection('properties').where('name', isEqualTo: propertyName).get();
    for (final doc in query.docs) {
      await doc.reference.update({'isSaved': isSaved});
    }
  }

  /// Owner submits a new property listing to Firestore.
  static Future<void> addProperty(Property property) async {
    await _db.collection('properties').add({
      'name': property.name,
      'area': property.area,
      'type': property.type,
      'rent': property.rent,
      'facilities': property.facilities,
      'seats': property.seats,
      'ownerName': property.ownerName.isNotEmpty ? property.ownerName : currentRegisteredName,
      'description': property.description,
      'available': property.available,
      'status': 'Pending', // Sent to Admin for approval
      'photos': property.photos,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Admin updates property status (Approved / Removed).
  static Future<void> updatePropertyStatus(String propertyName, String status) async {
    final query = await _db.collection('properties').where('name', isEqualTo: propertyName).get();
    for (final doc in query.docs) {
      await doc.reference.update({'status': status});
    }
  }

  /// Owner or Admin deletes a property document from Cloud Firestore.
  static Future<void> deleteProperty(String propertyName) async {
    final query = await _db.collection('properties').where('name', isEqualTo: propertyName).get();
    for (final doc in query.docs) {
      await doc.reference.delete();
    }
  }

  // ===========================================================================
  // INQUIRIES & REPORTS (FIRESTORE)
  // ===========================================================================

  /// Student sends a new inquiry to Firestore with contact information.
  static Future<void> sendInquiry({
    required String propertyName,
    required String ownerName,
    required String message,
    String studentName = 'Student',
    String studentPhone = '',
    String studentEmail = '',
    String ownerPhone = '',
    String ownerEmail = '',
  }) async {
    final sPhone = studentPhone.isNotEmpty ? studentPhone : currentRegisteredPhone;
    final sEmail = studentEmail.isNotEmpty ? studentEmail : currentRegisteredEmail;

    await _db.collection('inquiries').add({
      'propertyName': propertyName,
      'ownerName': ownerName,
      'ownerPhone': ownerPhone.isNotEmpty ? ownerPhone : '+92 300 9876543',
      'ownerEmail': ownerEmail.isNotEmpty ? ownerEmail : 'owner@example.com',
      'studentName': studentName.isNotEmpty ? studentName : (currentRegisteredName.isNotEmpty ? currentRegisteredName : 'Student'),
      'studentPhone': sPhone.isNotEmpty ? sPhone : '+92 300 1234567',
      'studentEmail': sEmail.isNotEmpty ? sEmail : 'student@university.edu',
      'message': message,
      'status': 'Pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Stream of all inquiries.
  static Stream<QuerySnapshot<Map<String, dynamic>>> getInquiriesStream() {
    return _db.collection('inquiries').snapshots();
  }

  /// Owner updates an inquiry's status in Cloud Firestore.
  static Future<void> updateInquiryStatus(String docId, String status) async {
    await _db.collection('inquiries').doc(docId).update({'status': status});
  }

  /// Stream of registered roommate users from Cloud Firestore.
  static Stream<List<Roommate>> getRoommatesStream() {
    final currentUid = _auth.currentUser?.uid;
    final currentName = currentRegisteredName.toLowerCase();

    return _db.collection('users').where('role', isEqualTo: 'student').snapshots().map((snapshot) {
      return snapshot.docs
          .where((doc) {
            if (currentUid != null && doc.id == currentUid) return false;
            final name = (doc.data()['name'] ?? '').toString().toLowerCase();
            if (currentName.isNotEmpty && name == currentName) return false;
            return true;
          })
          .map((doc) {
            final data = doc.data();
            final minB = data['minBudget'] ?? 15000;
            final maxB = data['maxBudget'] ?? 20000;
            final prefArea = data['preferredArea'] ?? 'Islamabad';
            return Roommate(
              name: data['name'] ?? 'Student',
              course: data['course'] ?? 'Student',
              budget: 'Rs $minB - $maxB',
              area: prefArea,
              tags: List<String>.from(data['lookingFor'] ?? ['Hostel']),
              match: '4 of 5 match',
            );
          }).toList();
    });
  }

  /// Student sends a roommate request to Firestore.
  static Future<void> sendRoommateRequest(String targetStudentName) async {
    await _db.collection('roommate_requests').add({
      'senderName': currentRegisteredName.isNotEmpty ? currentRegisteredName : 'Student',
      'receiverName': targetStudentName,
      'status': 'Pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Stream of roommate requests for the current user from Cloud Firestore.
  static Stream<QuerySnapshot<Map<String, dynamic>>> getRoommateRequestsStream() {
    return _db.collection('roommate_requests').snapshots();
  }

  /// Accept or reject a roommate request in Cloud Firestore.
  static Future<void> updateRoommateRequestStatus(String docId, String status) async {
    await _db.collection('roommate_requests').doc(docId).update({'status': status});
  }

  /// Stream of complaint and report documents from Cloud Firestore.
  static Stream<QuerySnapshot<Map<String, dynamic>>> getReportsStream() {
    return _db.collection('reports').snapshots();
  }

  /// Submits a complaint or report document to Cloud Firestore.
  static Future<void> addReport(Report report) async {
    await _db.collection('reports').add({
      'type': report.type,
      'title': report.title,
      'details': report.details,
      'resolved': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Admin resolves a report document in Cloud Firestore.
  static Future<void> resolveReport(String docId) async {
    await _db.collection('reports').doc(docId).update({'resolved': true});
  }
}
