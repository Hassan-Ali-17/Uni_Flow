class OcrParsedResult {
  final String courseName;
  final String title;
  final DateTime dueDate;
  final double weightage;
  final String submissionPlatform;
  final String description;
  final int effortScore; // predicted 1-5
  final int impactScore; // predicted 1-5

  OcrParsedResult({
    required this.courseName,
    required this.title,
    required this.dueDate,
    required this.weightage,
    required this.submissionPlatform,
    required this.description,
    required this.effortScore,
    required this.impactScore,
  });

  Map<String, dynamic> toMap() {
    return {
      'courseName': courseName,
      'title': title,
      'dueDate': dueDate.toIso8601String(),
      'weightage': weightage,
      'submissionPlatform': submissionPlatform,
      'description': description,
      'effortScore': effortScore,
      'impactScore': impactScore,
    };
  }
}

class OcrService {
  OcrService._();

  // Simulates OCR scan on text
  static Future<OcrParsedResult> parseText(String text) async {
    // Artificial latency for scanning effect
    await Future.delayed(const Duration(milliseconds: 1500));

    final cleanText = text.toLowerCase();

    // Default fallbacks
    String course = "General";
    String title = "Academic Task";
    DateTime due = DateTime.now().add(const Duration(days: 2));
    double weight = 5.0;
    String platform = "LMS";
    int effort = 3;
    int impact = 3;

    // Direct matchers for mock templates
    if (cleanText.contains("oop") || cleanText.contains("object oriented")) {
      course = "OOP";
      title = "Quiz 2: Object-Oriented Design";
      weight = 15.0;
      platform = "LMS";
      effort = 2;
      impact = 4;
      if (cleanText.contains("tomorrow")) {
        due = DateTime.now().add(const Duration(days: 1));
      }
    } else if (cleanText.contains("data structures") || cleanText.contains("dsa")) {
      course = "Data Structures";
      title = "Stack & Queue Implementation";
      weight = 10.0;
      platform = "Github";
      effort = 4;
      impact = 3;
      due = DateTime.now().add(const Duration(days: 4));
    } else if (cleanText.contains("database") || cleanText.contains("dbms")) {
      course = "Database Systems";
      title = "SQL Assignment 3";
      weight = 10.0;
      platform = "Portal";
      effort = 3;
      impact = 3;
      due = DateTime.now().add(const Duration(days: 7));
    } else if (cleanText.contains("calculus") || cleanText.contains("math")) {
      course = "Calculus III";
      title = "Derivative Worksheet";
      weight = 5.0;
      platform = "In-Class";
      effort = 3;
      impact = 2;
      due = DateTime.now().add(const Duration(days: 3));
    }

    // Try parsing weight from text like "15% weightage" or "10% weight" or "weight: 20%"
    final weightRegex = RegExp(r'(\d+)\s*%');
    final match = weightRegex.firstMatch(cleanText);
    if (match != null) {
      weight = double.tryParse(match.group(1) ?? '5.0') ?? weight;
    }

    return OcrParsedResult(
      courseName: course,
      title: title,
      dueDate: due,
      weightage: weight,
      submissionPlatform: platform,
      description: text,
      effortScore: effort,
      impactScore: impact,
    );
  }

  // Pre-configured mock templates for image uploads in demo
  static final List<Map<String, dynamic>> mockImageTemplates = [
    {
      'name': 'WhatsApp Group Notice (OOP)',
      'text': '⚠️ CLASS ANNOUNCEMENT ⚠️\nGuys, Quiz 2 tomorrow for OOP. 15% weightage. Covers Chapters 4 & 5. Upload on LMS by 11:00 PM. No extensions!',
    },
    {
      'name': 'Syllabus Page (Data Structures)',
      'text': 'Data Structures (CS-302)\nGrade Distribution:\n- Quizzes: 10%\n- Assignments: 20%\n- Midterm Exam: 30%\n- Final Term Project: 40%\nNote: Assignment 1 due in 4 days.',
    },
    {
      'name': 'LMS Notice Screen (Database Systems)',
      'text': 'Database Systems (CS-304)\nAssignment 3 - SQL Optimization has been posted. Submission platform: Student Portal. Deadline: July 10, Weightage: 10%. Please upload PDF.',
    }
  ];

  static Future<OcrParsedResult> parseMockImage(int templateIndex) async {
    final idx = templateIndex.clamp(0, mockImageTemplates.length - 1);
    final text = mockImageTemplates[idx]['text'] as String;
    return await parseText(text);
  }
}
