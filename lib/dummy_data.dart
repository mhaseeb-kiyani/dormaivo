import 'models.dart';

/// Active logged in owner name memory
String currentOwnerName = '';

/// Live lists (populated directly from Cloud Firestore)
final List<Property> properties = [];
final List<Inquiry> studentInquiries = [];
final List<Inquiry> ownerInquiries = [];
final List<Roommate> roommateMatches = [];
final List<Roommate> roommateRequests = [];
final List<AppUser> users = [];
final List<Report> reports = [];

void sendInquiry(Property property) {}
