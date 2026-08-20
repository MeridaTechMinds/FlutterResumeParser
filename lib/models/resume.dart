class Resume {
  final String id;
  final String fileUrl;
  final String name;
  final String phone;
  final String email;
  final String appliedRole;
  final String submissionDate;
  final String qualifications;
  final String experience;
  final String previousCompany;
  final String createdAt;
  final String updatedAt;

  Resume({
    required this.id,
    required this.fileUrl,
    required this.name,
    required this.phone,
    required this.email,
    required this.appliedRole,
    required this.submissionDate,
    this.qualifications = '',
    this.experience = '',
    this.previousCompany = '',
    required this.createdAt,
    required this.updatedAt,
  });

  factory Resume.fromJson(Map<String, dynamic> json) {
    return Resume(
      id: json['id']?.toString() ?? '',
      fileUrl: json['file_url']?.toString() ?? json['file']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Candidate Name',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      appliedRole: json['applied_role']?.toString() ?? 'Software Engineer',
      submissionDate: json['submission_date']?.toString() ?? '',
      qualifications: json['qualifications']?.toString() ?? '',
      experience: json['experience']?.toString() ?? '',
      previousCompany: json['previous_company']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'file_url': fileUrl,
      'name': name,
      'phone': phone,
      'email': email,
      'applied_role': appliedRole,
      'submission_date': submissionDate,
      'qualifications': qualifications,
      'experience': experience,
      'previous_company': previousCompany,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  Resume copyWith({
    String? id,
    String? fileUrl,
    String? name,
    String? phone,
    String? email,
    String? appliedRole,
    String? submissionDate,
    String? qualifications,
    String? experience,
    String? previousCompany,
    String? createdAt,
    String? updatedAt,
  }) {
    return Resume(
      id: id ?? this.id,
      fileUrl: fileUrl ?? this.fileUrl,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      appliedRole: appliedRole ?? this.appliedRole,
      submissionDate: submissionDate ?? this.submissionDate,
      qualifications: qualifications ?? this.qualifications,
      experience: experience ?? this.experience,
      previousCompany: previousCompany ?? this.previousCompany,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
