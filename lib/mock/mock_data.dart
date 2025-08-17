// import '../models/user.dart';
// import '../models/student.dart';
// import '../models/teacher.dart';
// import '../models/message.dart';
// import '../models/class_section.dart';
// import '../models/leave_request.dart';
//
// class MockData {
//   // Mock Users
//   static final List<User> mockUsers = [
//     User(
//       id: 1,
//       username: 'tn_student1',
//       email: 'student1@school.com',
//       firstName: 'Arjun',
//       lastName: 'Kumar',
//       role: 'student',
//       isActive: true,
//       createdAt: DateTime.now().subtract(const Duration(days: 30)),
//     ),
//     User(
//       id: 2,
//       username: 'tn_teacher1',
//       email: 'teacher1@school.com',
//       firstName: 'Priya',
//       lastName: 'Sharma',
//       role: 'teacher',
//       isActive: true,
//       createdAt: DateTime.now().subtract(const Duration(days: 60)),
//     ),
//   ];
//
//   // Mock Students
//   static final List<Student> mockStudents = [
//     Student(
//       id: 1,
//       userDetails: mockUsers[0],
//       fullName: 'Arjun Kumar',
//       rollNumber: 'TN001',
//       fatherName: 'Rajesh Kumar',
//       fatherPhone: '+91 9876543210',
//       phoneNumber: '+91 8765432109',
//       classId: 1,
//       sectionId: 1,
//       className: 'Class 10',
//       sectionName: 'A',
//       createdAt: DateTime.now().subtract(const Duration(days: 30)),
//     ),
//   ];
//
//   // Mock Teachers
//   static final List<Teacher> mockTeachers = [
//     Teacher(
//       id: 1,
//       userDetails: mockUsers[1],
//       fullName: 'Priya Sharma',
//       phoneNumber: '+91 9876543211',
//       fatherOrHusbandName: 'Suresh Sharma',
//       fatherOrHusbandPhone: '+91 9876543212',
//       createdAt: DateTime.now().subtract(const Duration(days: 60)),
//     ),
//   ];
//
//   // Mock Classes
//   static final List<ClassModel> mockClasses = [
//     ClassModel(
//       id: 1,
//       name: 'Class 10',
//       sections: [
//         Section(
//           id: 1,
//           name: 'A',
//           classId: 1,
//           createdAt: DateTime.now().subtract(const Duration(days: 90)),
//         ),
//         Section(
//           id: 2,
//           name: 'B',
//           classId: 1,
//           createdAt: DateTime.now().subtract(const Duration(days: 90)),
//         ),
//       ],
//       createdAt: DateTime.now().subtract(const Duration(days: 90)),
//     ),
//     ClassModel(
//       id: 2,
//       name: 'Class 9',
//       sections: [
//         Section(
//           id: 3,
//           name: 'A',
//           classId: 2,
//           createdAt: DateTime.now().subtract(const Duration(days: 90)),
//         ),
//         Section(
//           id: 4,
//           name: 'B',
//           classId: 2,
//           createdAt: DateTime.now().subtract(const Duration(days: 90)),
//         ),
//       ],
//       createdAt: DateTime.now().subtract(const Duration(days: 90)),
//     ),
//   ];
//
//   // Mock Messages
//   static final List<Message> mockMessages = [
//     Message(
//       id: 1,
//       senderDetails: mockUsers[1],
//       messageType: 'announcement',
//       subject: 'Homework Reminder',
//       content: 'Dear students, please remember to complete your mathematics homework for tomorrow\'s class. The assignment covers chapters 5 and 6.',
//       priority: 'medium',
//       recipientType: 'class',
//       isRead: false,
//       requiresResponse: false,
//       isSystemGenerated: false,
//       sentAt: DateTime.now().subtract(const Duration(hours: 2)),
//       createdAt: DateTime.now().subtract(const Duration(hours: 2)),
//     ),
//     Message(
//       id: 2,
//       senderDetails: mockUsers[1],
//       messageType: 'general',
//       subject: 'Class Schedule Update',
//       content: 'There has been a change in tomorrow\'s class schedule. The physics class has been moved from 2nd period to 4th period.',
//       priority: 'high',
//       recipientType: 'class',
//       isRead: true,
//       requiresResponse: false,
//       isSystemGenerated: false,
//       sentAt: DateTime.now().subtract(const Duration(days: 1)),
//       createdAt: DateTime.now().subtract(const Duration(days: 1)),
//     ),
//     Message(
//       id: 3,
//       messageType: 'announcement',
//       subject: 'School Holiday Notice',
//       content: 'The school will remain closed on Friday due to a local festival. Regular classes will resume on Monday.',
//       priority: 'medium',
//       recipientType: 'all',
//       isRead: false,
//       requiresResponse: false,
//       isSystemGenerated: true,
//       sentAt: DateTime.now().subtract(const Duration(days: 2)),
//       createdAt: DateTime.now().subtract(const Duration(days: 2)),
//     ),
//   ];
//
//   // Mock Leave Balance
//   static final LeaveBalance mockLeaveBalance = LeaveBalance(
//     id: 1,
//     teacherDetails: mockTeachers[0],
//     sickLeaveTotal: 12,
//     sickLeaveUsed: 2,
//     casualLeaveTotal: 10,
//     casualLeaveUsed: 1,
//     vacationLeaveTotal: 20,
//     vacationLeaveUsed: 5,
//     createdAt: DateTime.now().subtract(const Duration(days: 365)),
//   );
//
//   // Mock Leave Requests
//   static final List<LeaveRequest> mockLeaveRequests = [
//     LeaveRequest(
//       id: 1,
//       teacherDetails: mockTeachers[0],
//       leaveType: 'sick',
//       duration: 'full_day',
//       startDate: DateTime.now().subtract(const Duration(days: 10)),
//       endDate: DateTime.now().subtract(const Duration(days: 10)),
//       totalDays: 1,
//       reason: 'Fever and cold symptoms',
//       status: 'approved',
//       appliedDate: DateTime.now().subtract(const Duration(days: 12)),
//       reviewedDate: DateTime.now().subtract(const Duration(days: 11)),
//       reviewComments: 'Approved. Take care of your health.',
//       isEmergency: false,
//       createdAt: DateTime.now().subtract(const Duration(days: 12)),
//     ),
//     LeaveRequest(
//       id: 2,
//       teacherDetails: mockTeachers[0],
//       leaveType: 'casual',
//       duration: 'half_day',
//       startDate: DateTime.now().subtract(const Duration(days: 5)),
//       endDate: DateTime.now().subtract(const Duration(days: 5)),
//       totalDays: 1,
//       reason: 'Personal work',
//       status: 'pending',
//       appliedDate: DateTime.now().subtract(const Duration(days: 7)),
//       isEmergency: false,
//       createdAt: DateTime.now().subtract(const Duration(days: 7)),
//     ),
//   ];
//
//   // Mock Login Response
//   static Map<String, dynamic> getMockLoginResponse(String username, String password) {
//     // Find user by username
//     final user = mockUsers.firstWhere(
//       (u) => u.username == username,
//       orElse: () => throw 'Invalid credentials',
//     );
//
//     // Mock JWT tokens
//     return {
//       'access': 'mock_access_token_${user.id}',
//       'refresh': 'mock_refresh_token_${user.id}',
//       'user': user.toJson(),
//     };
//   }
//
//   // Mock Student Profile Response
//   static Map<String, dynamic> getMockStudentProfile(int userId) {
//     final student = mockStudents.firstWhere(
//       (s) => s.userDetails.id == userId,
//       orElse: () => throw 'Student not found',
//     );
//
//     return {
//       'results': [student.toJson()],
//     };
//   }
//
//   // Mock Teacher Profile Response
//   static Map<String, dynamic> getMockTeacherProfile(int userId) {
//     final teacher = mockTeachers.firstWhere(
//       (t) => t.userDetails.id == userId,
//       orElse: () => throw 'Teacher not found',
//     );
//
//     return {
//       'results': [teacher.toJson()],
//     };
//   }
//
//   // Mock Messages Response
//   static List<dynamic> getMockMessages() {
//     return mockMessages.map((m) => m.toJson()).toList();
//   }
//
//   // Mock Classes Response
//   static Map<String, dynamic> getMockClasses() {
//     return {
//       'results': mockClasses.map((c) => c.toJson()).toList(),
//     };
//   }
//
//   // Mock Leave Balance Response
//   static Map<String, dynamic> getMockLeaveBalance() {
//     return {
//       'results': [mockLeaveBalance],
//     };
//   }
//
//   // Mock Leave Requests Response
//   static List<dynamic> getMockLeaveRequests() {
//     return mockLeaveRequests.map((r) => r.toJson()).toList();
//   }
// }
