import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum RepairStatus {
  pending,
  working,
  completed,
  dispatched,
}

class Repair {
  final String id;
  RepairStatus status;
  String issue;
  String customer;
  String assignedTo;
  String expected;
  String entryDate;
  String deliveryDate;
  double progress;
  double amount;
  String? phone;
  String? whatsapp;
  String? dispatchNotes;
  String? bikeVehicleNo;
  String? fuelType;

  Repair({
    required this.id,
    required this.status,
    required this.issue,
    required this.customer,
    required this.assignedTo,
    required this.expected,
    required this.entryDate,
    required this.deliveryDate,
    required this.progress,
    required this.amount,
    this.phone,
    this.whatsapp,
    this.dispatchNotes,
    this.bikeVehicleNo,
    this.fuelType,
  });

  factory Repair.fromJson(Map<String, dynamic> json) {
    return Repair(
      id: json['id']?.toString() ?? '',
      status: RepairStatus.values.firstWhere(
        (e) => e.name.toLowerCase() == (json['status']?.toString().toLowerCase() ?? 'pending'),
        orElse: () => RepairStatus.pending,
      ),
      issue: json['issue']?.toString() ?? '',
      customer: json['customer']?.toString() ?? '',
      assignedTo: json['assignedTo']?.toString() ?? '',
      expected: json['expected']?.toString() ?? '',
      entryDate: json['entryDate']?.toString() ?? '',
      deliveryDate: json['deliveryDate']?.toString() ?? '',
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      phone: json['phone']?.toString(),
      whatsapp: json['whatsapp']?.toString(),
      dispatchNotes: json['dispatchNotes']?.toString(),
      bikeVehicleNo: json['bikeVehicleNo']?.toString(),
      fuelType: json['fuelType']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status.name,
      'issue': issue,
      'customer': customer,
      'assignedTo': assignedTo,
      'expected': expected,
      'entryDate': entryDate,
      'deliveryDate': deliveryDate,
      'progress': progress,
      'amount': amount,
      'phone': phone,
      'whatsapp': whatsapp,
      'dispatchNotes': dispatchNotes,
      'bikeVehicleNo': bikeVehicleNo,
      'fuelType': fuelType,
    };
  }
}

class Stat {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  Stat({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared employee model
// ─────────────────────────────────────────────────────────────────────────────
class AppEmployee {
  String name;
  String email;
  String mobile;
  int pendingWork;
  int completedWork;
  bool isActive;

  AppEmployee({
    required this.name,
    required this.email,
    this.mobile = 'Not added',
    required this.pendingWork,
    required this.completedWork,
    required this.isActive,
  });

  factory AppEmployee.fromJson(Map<String, dynamic> json) {
    return AppEmployee(
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? 'Not added',
      pendingWork: (json['pendingWork'] as num?)?.toInt() ?? 0,
      completedWork: (json['completedWork'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] == true || json['isActive']?.toString() == 'true',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'mobile': mobile,
      'pendingWork': pendingWork,
      'completedWork': completedWork,
      'isActive': isActive,
    };
  }

  double get pct {
    final total = pendingWork + completedWork;
    return total == 0 ? 0.0 : (completedWork / total);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Centralized app-wide store — single source of truth
// ─────────────────────────────────────────────────────────────────────────────
class AppStore {
  AppStore._();

  // ── Employees ─────────────────────────────────────────────────────────────
  static final List<AppEmployee> employees = [
    AppEmployee(
      name: 'Amit',
      email: 'rksalesbmt@gmail.com',
      pendingWork: 58,
      completedWork: 560,
      isActive: true,
    ),
    AppEmployee(
      name: 'ASHWINI MADAM',
      email: 'rksales1577@gmail.com',
      pendingWork: 1,
      completedWork: 0,
      isActive: true,
    ),
    AppEmployee(
      name: 'AMAN',
      email: 'rksales8315@gmail.com',
      pendingWork: 10,
      completedWork: 95,
      isActive: true,
    ),
    AppEmployee(
      name: 'PRAVIN',
      email: 'rksales.93@gmail.com',
      pendingWork: 4,
      completedWork: 42,
      isActive: true,
    ),
    AppEmployee(
      name: 'Suhas Pandhare',
      email: 'pune.suhas@gmail.com',
      pendingWork: 3,
      completedWork: 27,
      isActive: true,
    ),
    AppEmployee(
      name: 'Test Employee',
      email: 'testemployee@gmail.com',
      pendingWork: 0,
      completedWork: 0,
      isActive: false,
    ),
  ];

  // ── Audit Logs ────────────────────────────────────────────────────────────
  static final List<Map<String, dynamic>> auditLogs = [
    {
      'timestamp': '23 Jun 2026, 11:00 am',
      'user': 'ABCD (admin@admin.com)',
      'action': 'LOGIN',
      'details': "User 'ABCD' logged in.",
      'ip': '59.96.101.195',
    },
    {
      'timestamp': '22 Jun 2026, 5:11 pm',
      'user': 'ABCD (admin@admin.com)',
      'action': 'LOGIN',
      'details': "User 'ABCD' logged in.",
      'ip': '59.96.101.210',
    },
    {
      'timestamp': '22 Jun 2026, 2:38 pm',
      'user': 'ABCD (admin@admin.com)',
      'action': 'PROFILE_UPDATE',
      'details': 'Updated personal profile details.',
      'ip': '59.96.101.195',
    },
    {
      'timestamp': '22 Jun 2026, 2:37 pm',
      'user': 'ABCD (admin@admin.com)',
      'action': 'LOGIN',
      'details': "User 'ABCD' logged in.",
      'ip': '103.45.201.18',
    },
    {
      'timestamp': '22 Jun 2026, 2:36 pm',
      'user': 'ABCD (admin@admin.com)',
      'action': 'EMPLOYEE_CREATE',
      'details': "Created new employee 'Akash'.",
      'ip': '47.24.110.150',
    },
  ];

  // ── Helpers ───────────────────────────────────────────────────────────────
  /// Prepend a new audit log entry with the current timestamp.
  static void addLog({
    required String action,
    required String details,
    String user = 'Admin (admin@admin.com)',
    String ip = '127.0.0.1',
  }) {
    final now = DateTime.now();
    final formatted = DateFormat("d MMM yyyy, h:mm a").format(now).toLowerCase();
    final capitalised = formatted[0].toUpperCase() + formatted.substring(1);
    auditLogs.insert(0, {
      'timestamp': capitalised,
      'user': user,
      'action': action,
      'details': details,
      'ip': ip,
    });
  }

  /// Names of all active employees (used in dropdowns).
  static List<String> get activeEmployeeNames =>
      employees.where((e) => e.isActive).map((e) => e.name).toList();

  /// All employee names including inactive (used in audit log filter).
  static List<String> get allEmployeeNames =>
      employees.map((e) => e.name).toList();
}

// ─────────────────────────────────────────────────────────────────────────────
// Repairs store — kept separate since it has its own structure
// ─────────────────────────────────────────────────────────────────────────────
class AppData {
  static final List<Repair> allRepairs = [
    Repair(
      id: "1267",
      status: RepairStatus.pending,
      issue: "Enter monitor display issue",
      customer: "SHREE ENTERPRISES",
      assignedTo: "Suhas Pandhare",
      expected: "18 May 2026",
      entryDate: "14 May 2026",
      deliveryDate: "18 May 2026",
      progress: 15,
      amount: 0,
      phone: "9876543210",
      bikeVehicleNo: "MH12 AB 1234",
      fuelType: "Petrol",
    ),
    Repair(
      id: "1265",
      status: RepairStatus.dispatched,
      issue: "Acer CPU dead",
      customer: "Randhir G",
      assignedTo: "Amit",
      expected: "12 May 2026",
      entryDate: "10 May 2026",
      deliveryDate: "12 May 2026",
      progress: 100,
      amount: 500,
      phone: "9876543211",
      bikeVehicleNo: "MH14 XY 9876",
      fuelType: "Diesel",
    ),
    Repair(
      id: "1261",
      status: RepairStatus.pending,
      issue: "Lenovo laptop kyebord and touchpad issue",
      customer: "Anil kayegude",
      assignedTo: "Amit",
      expected: "14 May 2026",
      entryDate: "13 May 2026",
      deliveryDate: "13 May 2026",
      progress: 15,
      amount: 0,
      phone: "9876543212",
      bikeVehicleNo: "MH12 CD 4567",
      fuelType: "Petrol",
    ),
    Repair(
      id: "1260",
      status: RepairStatus.pending,
      issue: "Acer cpu cheking",
      customer: "Ganesh t",
      assignedTo: "Amit",
      expected: "12 May 2026",
      entryDate: "12 May 2026",
      deliveryDate: "13 May 2026",
      progress: 15,
      amount: 200,
      phone: "9876543213",
      bikeVehicleNo: "MH09 EF 5555",
      fuelType: "CNG",
    ),
    Repair(
      id: "1258",
      status: RepairStatus.pending,
      issue: "Dell laptop dead",
      customer: "OM Humbare",
      assignedTo: "Suhas Pandhare",
      expected: "15 May 2026",
      entryDate: "12 May 2026",
      deliveryDate: "15 May 2026",
      progress: 0,
      amount: 0,
      phone: "9876543214",
      bikeVehicleNo: "MH12 GH 9999",
      fuelType: "Electric",
    ),
    Repair(
      id: "1257",
      status: RepairStatus.pending,
      issue: "Epson printer dead",
      customer: "Praveen jagatap",
      assignedTo: "Amit",
      expected: "15 May 2026",
      entryDate: "12 May 2026",
      deliveryDate: "15 May 2026",
      progress: 0,
      amount: 0,
      phone: "9876543215",
      bikeVehicleNo: "MH12 JK 1111",
      fuelType: "Petrol",
    ),
    Repair(
      id: "1256",
      status: RepairStatus.working,
      issue: "HP Laptop screen replacement",
      customer: "Priya Sharma",
      assignedTo: "Suhas Pandhare",
      expected: "10 May 2026",
      entryDate: "08 May 2026",
      deliveryDate: "10 May 2026",
      progress: 60,
      amount: 3500,
      phone: "9876543216",
      bikeVehicleNo: "MH14 LM 2222",
      fuelType: "Petrol",
    ),
    Repair(
      id: "1255",
      status: RepairStatus.completed,
      issue: "Dell motherboard repair",
      customer: "Rajesh Kumar",
      assignedTo: "Amit",
      expected: "09 May 2026",
      entryDate: "07 May 2026",
      deliveryDate: "09 May 2026",
      progress: 100,
      amount: 4200,
      phone: "9876543217",
      bikeVehicleNo: "MH12 NP 3333",
      fuelType: "Diesel",
    ),
  ];
}
