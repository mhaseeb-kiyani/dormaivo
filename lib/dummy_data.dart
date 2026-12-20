import 'models.dart';

// Fake data so the app works without a backend.
// Later: replace these lists with data read from Cloud Firestore.

/// The owner who is "logged in" on the owner screens.
const currentOwnerName = 'Ahmed Khan';

final List<Property> properties = [
  Property(
    name: 'Green Valley Boys Hostel',
    area: 'G-11, Islamabad',
    type: 'Hostel',
    rent: 14000,
    facilities: ['WiFi', 'Meals', 'Laundry'],
    seats: 3,
    description:
        'Shared rooms for 2 to 3 students with a quiet study area. Rent includes electricity and two meals a day.',
    ownerName: 'Ahmed Khan',
    status: 'Approved',
  ),
  Property(
    name: 'Sunrise Shared Flat',
    area: 'H-12, Islamabad',
    type: 'Shared',
    rent: 22000,
    facilities: ['WiFi', 'AC', 'Furnished'],
    seats: 1,
    description: 'One room is free in a furnished flat shared by three students.',
    ownerName: 'Ahmed Khan',
    status: 'Approved',
    isSaved: true,
  ),
  Property(
    name: 'Student Nest Room',
    area: 'I-8, Islamabad',
    type: 'Room',
    rent: 18500,
    facilities: ['Furnished', 'Attached bathroom'],
    seats: 0,
    available: false,
    description: 'A single furnished room with an attached bathroom.',
    ownerName: 'Ahmed Khan',
    status: 'Approved',
  ),
  Property(
    name: 'Maple Residency Hostel',
    area: 'F-10, Islamabad',
    type: 'Hostel',
    rent: 16000,
    facilities: ['WiFi', 'Meals', 'Parking'],
    seats: 5,
    description: 'Hostel close to the main road with parking and meals.',
    ownerName: 'Imran Shah',
    status: 'Approved',
  ),
  Property(
    name: 'Blue Orchid Girls Hostel',
    area: 'F-11, Islamabad',
    type: 'Hostel',
    rent: 17000,
    facilities: ['WiFi', 'Meals', 'AC'],
    seats: 4,
    description: 'Safe hostel for girls with meals and AC rooms.',
    ownerName: 'Imran Shah',
    status: 'Pending',
  ),
  Property(
    name: 'City Heights Apartment',
    area: 'G-10, Islamabad',
    type: 'Apartment',
    rent: 30000,
    facilities: ['WiFi', 'AC', 'Furnished', 'Parking'],
    seats: 2,
    description: 'Two-bedroom apartment for students who want more space.',
    ownerName: 'Imran Shah',
    status: 'Pending',
  ),
];

/// Inquiries the student has sent.
final List<Inquiry> studentInquiries = [
  Inquiry(
    propertyName: 'Green Valley Boys Hostel',
    message: 'Is a seat available from next month?',
    time: 'Sent today',
  ),
  Inquiry(
    propertyName: 'Sunrise Shared Flat',
    message: 'Can I visit this weekend?',
    time: 'Sent 2 days ago',
    status: 'Accepted',
  ),
  Inquiry(
    propertyName: 'Student Nest Room',
    message: 'Is the room still available?',
    time: 'Sent 5 days ago',
    status: 'Rejected',
  ),
];

/// Inquiries the owner has received.
final List<Inquiry> ownerInquiries = [
  Inquiry(
    propertyName: 'Green Valley Boys Hostel',
    studentName: 'Bilal Ahmed',
    course: 'Computer Science',
    message: 'Salaam, is a seat still available from next month? I can visit this weekend.',
    time: 'Today',
  ),
  Inquiry(
    propertyName: 'Sunrise Shared Flat',
    studentName: 'Sara Khan',
    course: 'Business Administration',
    message: 'Hi, I am looking for a shared room from October. Is WiFi included in the rent?',
    time: 'Yesterday',
  ),
];

/// Students who match the logged-in student's roommate preferences.
final List<Roommate> roommateMatches = [
  Roommate(
    name: 'Hamza R.',
    course: 'Computer Science, 3rd year',
    budget: 'Rs 15,000 - 20,000',
    area: 'G-11',
    tags: ['Non-smoker', 'Early sleeper'],
    match: '5 of 5 match',
  ),
  Roommate(
    name: 'Ayesha S.',
    course: 'Business Administration, 2nd year',
    budget: 'Rs 14,000 - 22,000',
    area: 'G-11',
    tags: ['Non-smoker', 'Flexible sleep'],
    match: '4 of 5 match',
  ),
  Roommate(
    name: 'Usman T.',
    course: 'Electrical Engineering, 4th year',
    budget: 'Rs 18,000 - 25,000',
    area: 'H-12',
    tags: ['Night owl'],
    match: '3 of 5 match',
  ),
];

/// Roommate requests other students sent to the logged-in student.
final List<Roommate> roommateRequests = [
  Roommate(
    name: 'Fatima Z.',
    course: 'Software Engineering, 2nd year',
    budget: 'Rs 12,000 - 18,000',
    area: 'F-10',
    tags: ['Non-smoker', 'Early sleeper'],
    match: '4 of 5 match',
  ),
  Roommate(
    name: 'Ali Raza',
    course: 'Computer Science, 1st year',
    budget: 'Rs 15,000 - 19,000',
    area: 'G-11',
    tags: ['Non-smoker'],
    match: '4 of 5 match',
  ),
];

/// All accounts, as the admin sees them.
final List<AppUser> users = [
  AppUser(name: 'Bilal Ahmed', email: 'bilal@student.edu', role: 'Student'),
  AppUser(name: 'Sara Khan', email: 'sara@student.edu', role: 'Student'),
  AppUser(name: 'Zain Malik', email: 'zain@student.edu', role: 'Student', isBlocked: true),
  AppUser(name: 'Ahmed Khan', email: 'ahmed@example.com', role: 'Owner'),
  AppUser(name: 'Imran Shah', email: 'imran@example.com', role: 'Owner'),
];

final List<Report> reports = [
  Report(
    type: 'Listing report',
    title: 'Maple Residency Hostel',
    details: 'Photos do not match the real place and the rent is different. Reported by Bilal Ahmed.',
    time: '3 hours ago',
  ),
  Report(
    type: 'User report',
    title: 'Zain Malik',
    details: 'Rude messages in a roommate request. Reported by Sara Khan.',
    time: 'Yesterday',
  ),
  Report(
    type: 'Complaint',
    title: 'Owner is not replying to inquiries',
    details: 'From Sara Khan about Sunrise Shared Flat.',
    time: '2 days ago',
  ),
];

/// Adds a new inquiry from the student.
/// Later: save it in Cloud Firestore instead.
void sendInquiry(Property property) {
  studentInquiries.insert(
    0,
    Inquiry(
      propertyName: property.name,
      message: 'Hello, is this place still available?',
      time: 'Sent just now',
    ),
  );
}
