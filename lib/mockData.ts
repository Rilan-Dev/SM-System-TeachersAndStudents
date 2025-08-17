// Mock data for development and fallback
export const mockClasses = [
  { id: 1, name: "Class 1", description: "First Grade" },
  { id: 2, name: "Class 2", description: "Second Grade" },
  { id: 3, name: "Class 3", description: "Third Grade" },
  { id: 4, name: "Class 4", description: "Fourth Grade" },
  { id: 5, name: "Class 5", description: "Fifth Grade" },
  { id: 6, name: "Class 6", description: "Sixth Grade" },
  { id: 7, name: "Class 7", description: "Seventh Grade" },
  { id: 8, name: "Class 8", description: "Eighth Grade" },
  { id: 9, name: "Class 9", description: "Ninth Grade" },
  { id: 10, name: "Class 10", description: "Tenth Grade" },
]

export const mockSections = [
  { id: 1, name: "A", class_id: 1 },
  { id: 2, name: "B", class_id: 1 },
  { id: 3, name: "C", class_id: 1 },
  { id: 4, name: "A", class_id: 2 },
  { id: 5, name: "B", class_id: 2 },
  { id: 6, name: "A", class_id: 3 },
  { id: 7, name: "B", class_id: 3 },
  { id: 8, name: "C", class_id: 3 },
]

export const mockStudents = [
  {
    id: 1,
    full_name: "John Doe",
    roll_number: "STU001",
    class_id: { id: 1, name: "Class 1" },
    section_id: { id: 1, name: "A" },
    father_name: "Robert Doe",
    father_phone: "9876543210",
    phone_number: "9876543211",
    created_at: "2024-01-15T10:30:00Z",
  },
  {
    id: 2,
    full_name: "Jane Smith",
    roll_number: "STU002",
    class_id: { id: 1, name: "Class 1" },
    section_id: { id: 1, name: "A" },
    father_name: "Michael Smith",
    father_phone: "9876543212",
    phone_number: "9876543213",
    created_at: "2024-01-16T11:00:00Z",
  },
  {
    id: 3,
    full_name: "Alice Johnson",
    roll_number: "STU003",
    class_id: { id: 2, name: "Class 2" },
    section_id: { id: 4, name: "A" },
    father_name: "David Johnson",
    father_phone: "9876543214",
    phone_number: "9876543215",
    created_at: "2024-01-17T09:15:00Z",
  },
  {
    id: 4,
    full_name: "Bob Wilson",
    roll_number: "STU004",
    class_id: { id: 2, name: "Class 2" },
    section_id: { id: 5, name: "B" },
    father_name: "James Wilson",
    father_phone: "9876543216",
    phone_number: "9876543217",
    created_at: "2024-01-18T14:20:00Z",
  },
  {
    id: 5,
    full_name: "Carol Brown",
    roll_number: "STU005",
    class_id: { id: 3, name: "Class 3" },
    section_id: { id: 6, name: "A" },
    father_name: "William Brown",
    father_phone: "9876543218",
    phone_number: "9876543219",
    created_at: "2024-01-19T16:45:00Z",
  },
]

export const mockTeachers = [
  {
    id: 1,
    full_name: "Dr. Sarah Williams",
    phone_number: "9876543220",
    father_or_husband_name: "John Williams",
    father_or_husband_phone: "9876543221",
    subject: "Mathematics",
    created_at: "2024-01-10T08:00:00Z",
  },
  {
    id: 2,
    full_name: "Prof. Mark Davis",
    phone_number: "9876543222",
    father_or_husband_name: "Robert Davis",
    father_or_husband_phone: "9876543223",
    subject: "Science",
    created_at: "2024-01-11T09:30:00Z",
  },
  {
    id: 3,
    full_name: "Ms. Emily Chen",
    phone_number: "9876543224",
    father_or_husband_name: "Li Chen",
    father_or_husband_phone: "9876543225",
    subject: "English",
    created_at: "2024-01-12T10:15:00Z",
  },
]

export const mockAcademicYears = [
  { id: 1, year: "2023-2024", is_current: false },
  { id: 2, year: "2024-2025", is_current: true },
  { id: 3, year: "2025-2026", is_current: false },
]

export const mockAttendance = [
  {
    id: 1,
    user: { id: 1, full_name: "John Doe" },
    date: "2024-01-20",
    status: "present",
    type: "student",
    created_at: "2024-01-20T09:00:00Z",
  },
  {
    id: 2,
    user: { id: 2, full_name: "Jane Smith" },
    date: "2024-01-20",
    status: "absent",
    type: "student",
    created_at: "2024-01-20T09:00:00Z",
  },
]

export const mockPayments = [
  {
    id: 1,
    student: { id: 1, full_name: "John Doe" },
    amount_paid: 5000,
    payment_date: "2024-01-15",
    fee_type: "tuition",
    created_at: "2024-01-15T10:00:00Z",
  },
  {
    id: 2,
    student: { id: 2, full_name: "Jane Smith" },
    amount_paid: 3000,
    payment_date: "2024-01-16",
    fee_type: "transport",
    created_at: "2024-01-16T11:00:00Z",
  },
]

export const mockMedicalRecords = [
  {
    id: 1,
    student: { id: 1, full_name: "John Doe" },
    emergency_note: "Allergic to peanuts",
    created_at: "2024-01-10T12:00:00Z",
  },
  {
    id: 2,
    student: { id: 2, full_name: "Jane Smith" },
    emergency_note: "Asthma - carries inhaler",
    created_at: "2024-01-11T13:00:00Z",
  },
]

export const mockDashboardData = {
  analytics: {
    totalStudents: 1247,
    totalTeachers: 89,
    totalClasses: 24,
    presentToday: 92.5,
    absentToday: 94,
    totalPayments: 2850000,
    pendingPayments: 125000,
    medicalRecords: 156,
    attendanceStats: {
      present: 1153,
      absent: 94,
      total_marked: 1247,
      percentage: 92.5,
    },
  },
  recentActivity: [
    {
      type: "student_registration",
      title: "New student registered",
      description: "Alice Johnson - Class 3",
      timestamp: "2024-01-20T10:30:00Z",
      icon: "user-plus",
      color: "green",
    },
    {
      type: "payment",
      title: "Payment received",
      description: "₹5,000 from John Doe",
      timestamp: "2024-01-20T09:15:00Z",
      icon: "dollar-sign",
      color: "yellow",
    },
    {
      type: "attendance",
      title: "Attendance marked",
      description: "Class 1-A - 28 students present",
      timestamp: "2024-01-20T08:45:00Z",
      icon: "calendar-check",
      color: "blue",
    },
  ],
  alerts: [
    {
      type: "payment",
      title: "Pending Payments",
      description: "₹125,000 in pending fee payments",
      priority: "high",
      icon: "alert-circle",
      color: "red",
      action_url: "/admin/finance/payments",
    },
    {
      type: "reminder",
      title: "Fee Collection",
      description: "Monthly fee collection due in 5 days",
      priority: "medium",
      icon: "dollar-sign",
      color: "yellow",
      action_url: "/admin/finance/collection",
    },
    {
      type: "schedule",
      title: "Exam Schedule",
      description: "Mid-term exams starting next week",
      priority: "info",
      icon: "calendar",
      color: "blue",
      action_url: "/admin/exams/schedule",
    },
  ],
}
