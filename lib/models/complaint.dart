class Complaint {
  final String id;
  final String name;
  final int age;
  final String occupation;
  final String contactNumber;
  final String address;
  final Map<String, dynamic> culpritDetails;
  final String category;
  final String description;
  final String userId;
  final String userName;
  final String userEmail;
  final DateTime createdAt;
  final List<String> attachments;
  final String status;
  final List<Map<String, dynamic>> adminComments;
  final String? assignedTo;
  final String? assignedToName;
  final DateTime? assignedAt;

  Complaint({
    required this.id,
    required this.name,
    required this.age,
    required this.occupation,
    required this.contactNumber,
    required this.address,
    required this.culpritDetails,
    required this.category,
    required this.description,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.createdAt,
    this.attachments = const [],
    this.status = 'Pending Review',
    this.adminComments = const [],
    this.assignedTo,
    this.assignedToName,
    this.assignedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'occupation': occupation,
      'contactNumber': contactNumber,
      'address': address,
      'culpritDetails': culpritDetails,
      'category': category,
      'description': description,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'createdAt': createdAt.toIso8601String(),
      'attachments': attachments,
      'status': status,
      'adminComments': adminComments,
      'assignedTo': assignedTo,
      'assignedToName': assignedToName,
      'assignedAt': assignedAt?.toIso8601String(),
    };
  }

  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      id: json['id'],
      name: json['name'],
      age: json['age'],
      occupation: json['occupation'],
      contactNumber: json['contactNumber'],
      address: json['address'],
      culpritDetails: json['culpritDetails'],
      category: json['category'],
      description: json['description'],
      userId: json['userId'],
      userName: json['userName'],
      userEmail: json['userEmail'],
      createdAt: DateTime.parse(json['createdAt']),
      attachments: List<String>.from(json['attachments'] ?? []),
      status: json['status'] ?? 'Pending Review',
      adminComments: List<Map<String, dynamic>>.from(json['adminComments'] ?? []),
      assignedTo: json['assignedTo'],
      assignedToName: json['assignedToName'],
      assignedAt: json['assignedAt'] != null ? DateTime.parse(json['assignedAt']) : null,
    );
  }
}
