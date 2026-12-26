/// The three kinds of users in the app.
enum UserRole { student, owner, admin }

/// Choices used in the search filters and in the owner's listing form.
const propertyTypes = ['Room', 'Hostel', 'Flat', 'Apartment', 'Shared'];
const allFacilities = [
  'WiFi',
  'Meals',
  'Furnished',
  'Attached bathroom',
  'AC',
  'Laundry',
  'Parking',
];

/// A room, hostel, flat or apartment listed by an owner.
class Property {
  String name;
  String area;
  String type;
  int rent;
  List<String> facilities;
  int seats;
  bool available;
  String description;
  String ownerName;
  String status; // Pending, Approved or Removed
  bool isSaved;
  List<String> photos;

  Property({
    required this.name,
    required this.area,
    required this.type,
    required this.rent,
    required this.facilities,
    required this.seats,
    required this.ownerName,
    this.description = '',
    this.available = true,
    this.status = 'Pending',
    this.isSaved = false,
    List<String>? photos,
  }) : photos = photos ?? const [
          'https://images.unsplash.com/photo-1555854877-bab0e564b8d5?auto=format&fit=crop&w=800&q=80',
          'https://images.unsplash.com/photo-1595526114035-0d45ed16cfbf?auto=format&fit=crop&w=800&q=80',
          'https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=800&q=80',
        ];

  String get availabilityText => available ? '$seats left' : 'Not available';
}

/// A message a student sends to a property owner.
class Inquiry {
  final String propertyName;
  final String studentName;
  final String course;
  final String message;
  final String time;
  String status; // Pending, Accepted or Rejected

  Inquiry({
    required this.propertyName,
    required this.message,
    required this.time,
    this.studentName = 'You',
    this.course = '',
    this.status = 'Pending',
  });
}

/// Another student who can be a roommate.
class Roommate {
  final String name;
  final String course;
  final String budget;
  final String area;
  final List<String> tags;
  final String match; // for example "4 of 5 match"
  bool requestSent = false; // used in the Matches list
  String status = 'Pending'; // used in the received Requests list

  Roommate({
    required this.name,
    required this.course,
    required this.budget,
    required this.area,
    required this.tags,
    required this.match,
  });
}

/// A student or an owner account, as the admin sees it.
class AppUser {
  final String name;
  final String email;
  final String role; // Student or Owner
  bool isBlocked;

  AppUser({
    required this.name,
    required this.email,
    required this.role,
    this.isBlocked = false,
  });
}

/// A reported listing, a reported user or a complaint.
class Report {
  final String type; // Listing report, User report or Complaint
  final String title;
  final String details;
  final String time;
  bool resolved;

  Report({
    required this.type,
    required this.title,
    required this.details,
    required this.time,
    this.resolved = false,
  });
}

/// The filters a student picks on the Filters screen.
class SearchFilter {
  static const lowestRent = 5000;
  static const highestRent = 50000;

  Set<String> types;
  Set<String> facilities;
  int minRent;
  int maxRent;

  SearchFilter({
    Set<String>? types,
    Set<String>? facilities,
    this.minRent = lowestRent,
    this.maxRent = highestRent,
  })  : types = types ?? {},
        facilities = facilities ?? {};
}
