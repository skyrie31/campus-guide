import '../models/faq_model.dart';
import '../models/location_model.dart';
import '../models/procedure_model.dart';
import '../models/school_info_model.dart';
import 'shared_campus_data.dart';

class SampleDataService {
  static List<LocationModel>? _remoteLocations;
  static List<ProcedureModel>? _remoteProcedures;
  static List<FaqModel>? _remoteFaqs;
  static List<SchoolInfoModel>? _remoteInformation;
  static List<LocationModel> get locations => _remoteLocations ?? _locations;
  static List<ProcedureModel> get procedures =>
      _remoteProcedures ?? _procedures;
  static List<FaqModel> get faqs => _remoteFaqs ?? _faqs;
  static List<SchoolInfoModel> get schoolInformation =>
      _remoteInformation ?? _schoolInformation;

  static void replaceRemote(List<Map<String, dynamic>> rows) {
    final locations = <LocationModel>[];
    final procedures = <ProcedureModel>[];
    final faqs = <FaqModel>[];
    final information = <SchoolInfoModel>[];
    for (final row in SharedCampusData.merge(rows)) {
      final d = row['details'] as Map<String, dynamic>;
      switch (row['kind']) {
        case 'location':
          locations.add(
            LocationModel(
              id: row['id'],
              name: row['title'],
              building: d['building'] ?? '',
              room: d['room'] ?? '',
              description: row['body'],
              officeHours: d['officeHours'] ?? '',
              contact: d['contact'] ?? '',
              mapPosition: d['mapPosition'] ?? '',
              category: row['category'],
            ),
          );
        case 'procedure':
          procedures.add(
            ProcedureModel(
              id: row['id'],
              title: row['title'],
              description: row['body'],
              requirements: List<String>.from(d['requirements'] ?? []),
              steps: List<String>.from(d['steps'] ?? []),
              office: d['office'] ?? '',
              locationId: row['location_id'] ?? '',
            ),
          );
        case 'faq':
          faqs.add(
            FaqModel(
              id: row['id'],
              question: row['title'],
              answer: row['body'],
              category: row['category'],
              keywords: List<String>.from(d['keywords'] ?? []),
            ),
          );
        case 'information':
          information.add(
            SchoolInfoModel(
              id: row['id'],
              title: row['title'],
              category: row['category'],
              content: row['body'],
            ),
          );
      }
    }
    _remoteLocations = List.unmodifiable(locations);
    _remoteProcedures = List.unmodifiable(procedures);
    _remoteFaqs = List.unmodifiable(faqs);
    _remoteInformation = List.unmodifiable(information);
  }

  static const List<LocationModel> _locations = [
    LocationModel(
      id: 'LOC001',
      category: 'Offices',
      name: 'Registrar\'s Office',
      building: 'Administration Building',
      room: 'Ground Floor',
      description: 'Handles student records, enrollment documents, certifications, and other academic records.',
      officeHours: 'Monday to Friday, 8:00 AM - 5:00 PM',
      contact: 'Visit the Administration Building office desk for assistance.',
      mapPosition: 'Administration Building',
    ),

    LocationModel(
      id: 'LOC002',
      category: 'Academic',
      name: 'Library / LIRC',
      building: 'Learning and Information Resource Center (LIRC)',
      room: 'LIRC Building',
      description: 'Provides students with access to learning resources, references, study spaces, and information services.',
      officeHours: 'Monday to Friday, 8:00 AM - 5:00 PM',
      contact: 'Ask the LIRC staff for assistance.',
      mapPosition: 'Learning and Information Resource Center (LIRC)',
    ),

    LocationModel(
      id: 'LOC003',
      category: 'Offices',
      name: 'Accounting Office',
      building: 'Administration Building',
      room: 'Ground Floor',
      description: 'Assists students with payment-related concerns, account inquiries, and other financial transactions.',
      officeHours: 'Monday to Friday, 8:00 AM - 5:00 PM',
      contact: 'Visit the Administration Building office desk for assistance.',
      mapPosition: 'Administration Building',
    ),

    LocationModel(
      id: 'LOC004',
      category: 'Services',
      name: 'Student Affairs Office',
      building: 'Student Center',
      room: 'Student Center',
      description: 'Provides student support and assistance for common student concerns and campus activities.',
      officeHours: 'Monday to Friday, 8:00 AM - 5:00 PM',
      contact: 'Visit the Student Center for assistance.',
      mapPosition: 'Student Center',
    ),
  ];

  static const List<ProcedureModel> _procedures = [
    ProcedureModel(
      id: 'PROC001',
      title: 'Enrollment',
      description:
          'A simple guide for students completing the enrollment process.',
      requirements: [
        'Student identification or valid ID',
        'Required enrollment documents',
        'Completed enrollment form',
      ],
      steps: [
        'Proceed to the designated enrollment or Registrar\'s office.',
        'Prepare and submit the required documents.',
        'Complete the necessary enrollment forms.',
        'Follow the instructions provided by the assigned staff.',
        'Wait for the enrollment transaction to be processed.',
      ],
      office: 'Registrar\'s Office',
      locationId: 'LOC001',
    ),

    ProcedureModel(
      id: 'PROC002',
      title: 'Student ID Application',
      description: 'A simple guide for students applying for their school identification card.',
      requirements: [
        'Enrollment confirmation',
        'Valid identification',
        'Completed student ID form',
      ],
      steps: [
        'Proceed to the designated student services office.',
        'Present your enrollment confirmation and identification.',
        'Complete the student ID application form.',
        'Have your photo taken if required.',
        'Wait for the ID processing.',
        'Claim your student ID when it is ready.',
      ],
      office: 'Student Affairs Office',
      locationId: 'LOC004',
    ),

    ProcedureModel(
      id: 'PROC003',
      title: 'Document Request',
      description: 'A simple guide for requesting common school documents.',
      requirements: [
        'Valid identification',
        'Completed document request form',
        'Student information needed for verification',
      ],
      steps: [
        'Visit the Registrar\'s Office at the Administration Building.',
        'Ask for the appropriate document request form.',
        'Complete the required information.',
        'Submit the form and identification for verification.',
        'Follow the instructions provided by the office.',
        'Claim the requested document when it is ready.',
      ],
      office: 'Registrar\'s Office',
      locationId: 'LOC001',
    ),

    ProcedureModel(
      id: 'PROC004',
      title: 'Clearance',
      description:
          'A simple guide for completing a student clearance transaction.',
      requirements: [
        'Clearance form',
        'Valid identification',
        'Required signatures or confirmations',
      ],
      steps: [
        'Obtain the appropriate clearance form.',
        'Visit the offices included in the clearance process.',
        'Present the form and required identification.',
        'Secure the necessary signatures or confirmations.',
        'Review the completed clearance form.',
        'Submit the completed clearance to the designated office.',
      ],
      office: 'Administration Building',
      locationId: 'LOC001',
    ),
  ];

  // ============================================================
  // FAQs
  // ============================================================

  static const List<FaqModel> _faqs = [
    FaqModel(
      id: 'FAQ001',
      question: 'Where is the Registrar?',
      answer: 'The Registrar\'s Office is located in the Administration Building. Ask the office staff for assistance when you arrive.',
      keywords: [
        'registrar',
        'records',
        'registration',
        'transcript',
        'documents',
      ],
      category: 'Offices',
    ),

    FaqModel(
      id: 'FAQ002',
      question: 'Where is the Library?',
      answer: 'The library and learning resource area is located at the Learning and Information Resource Center (LIRC).',
      keywords: [
        'library',
        'lirc',
        'books',
        'reading',
        'learning',
        'resources',
      ],
      category: 'Locations',
    ),

    FaqModel(
      id: 'FAQ003',
      question: 'Where is the Accounting Office?',
      answer: 'The Accounting Office is located in the Administration Building. Visit the office desk for payment and account-related assistance.',
      keywords: ['accounting', 'payment', 'fees', 'finance', 'tuition'],
      category: 'Offices',
    ),

    FaqModel(
      id: 'FAQ004',
      question: 'How do I get my student ID?',
      answer: 'Start by checking with the Student Affairs Office at the Student Center. Bring your enrollment confirmation and valid identification.',
      keywords: ['student id', 'id', 'identification', 'school id'],
      category: 'Procedures',
    ),

    FaqModel(
      id: 'FAQ005',
      question: 'How do I enroll?',
      answer: 'Check the Enrollment procedure in the Procedures section of CampusGuide. The guide provides the basic documents and steps for completing an enrollment transaction.',
      keywords: ['enroll', 'enrollment', 'registration'],
      category: 'Procedures',
    ),
  ];

  // ============================================================
  // SCHOOL INFORMATION
  // ============================================================

  static const List<SchoolInfoModel> _schoolInformation = [
    // ============================================================
    // SCHOOL OVERVIEW
    // ============================================================

    SchoolInfoModel(
      id: 'INFO001',
      title: 'School Overview',
      category: 'About',
      content:
          'Davao del Norte State College (DNSC) is a public college located in New Visayas, Panabo City, Philippines. The College provides instruction and progressive leadership in education, engineering, arts, sciences, fisheries, and other fields.\n\n'
          'DNSC was established as Davao del Norte State College on February 14, 1995. Its roots can be traced to the Davao del Norte School of Fisheries, established in 1969.',
    ),

    // ============================================================
    // HISTORY
    // ============================================================
    SchoolInfoModel(
      id: 'INFO002',
      title: 'History of the School',
      category: 'About',
      content:
          'Davao del Norte State College traces its roots to the Davao del Norte School of Fisheries, which was established in 1969.\n\n'
          'The institution later became the Davao Regional Institute of Fisheries Technology. On February 14, 1995, Republic Act No. 7879 converted the institution into Davao del Norte State College.\n\n'
          'Since then, DNSC has continued to develop its academic programs, research, extension services, infrastructure, and community partnerships.',
    ),

    // ============================================================
    // VISION
    // ============================================================
    SchoolInfoModel(
      id: 'INFO003',
      title: 'Vision',
      category: 'Institutional Identity',
      content: 'An Institution Leading in Agri-Fisheries and Socio-Cultural Development in the ASEAN Region',
    ),

    SchoolInfoModel(
      id: 'INFO004',
      title: 'Mission',
      category: 'Institutional Identity',
      content: 'DNSC shall produce future-ready workforce, create innovative solutions and technologies, empower communities, and uphold good governance towards sustainable development.',
    ),

    SchoolInfoModel(
      id: 'INFO005',
      title: 'Core Values',
      category: 'Institutional Identity',
      content:
          'The College commits to pursue our vision, accomplish our mission, and achieve our goals through our core values of:\n\n'
          '• Stewardship\n'
          '• Adaptability and Excellence\n'
          '• Integrity and Innovativeness\n'
          '• Love of God and Country',
    ),

    SchoolInfoModel(
      id: 'INFO006',
      title: 'Institute of Business and Public Affairs',
      category: 'College Departments',
      content:
          'Institute of Business and Public Affairs (IBPA)\n\n'
          'Programs offered:\n\n'
          '• Bachelor of Science in Social Work (BSSW)\n'
          '• Bachelor of Public Administration (BPA)\n'
          '• Bachelor of Science in Disaster and Resilience Management (BSDRM)\n'
          '• Bachelor of Science in Tourism Management (BSTM)',
    ),

    // ============================================================
    // INSTITUTE OF TEACHER EDUCATION
    // ============================================================
    SchoolInfoModel(
      id: 'INFO007',
      title: 'Institute of Teacher Education',
      category: 'College Departments',
      content:
          'Institute of Teacher Education (ITED)\n\n'
          'Programs offered:\n\n'
          '• Bachelor of Arts in Communication (BACOMM)\n'
          '• Bachelor of Secondary Education major in English (BSEd English)\n'
          '• Bachelor of Secondary Education major in Mathematics (BSEd Mathematics)\n'
          '• Bachelor of Secondary Education major in Science (BSEd Science)\n'
          '• Bachelor of Technology and Livelihood Education (BTLEd)\n'
          '• Bachelor of Physical Education (BPEd)',
    ),

    // ============================================================
    // INSTITUTE OF COMPUTING
    // ============================================================
    SchoolInfoModel(
      id: 'INFO008',
      title: 'Institute of Computing',
      category: 'College Departments',
      content:
          'Institute of Computing (IC)\n\n'
          'Programs offered:\n\n'
          '• Bachelor of Science in Information Technology (BSIT)\n'
          '• Bachelor of Science in Information Systems (BSIS)',
    ),

    // ============================================================
    // INSTITUTE OF AQUATIC AND APPLIED SCIENCES
    // ============================================================
    SchoolInfoModel(
      id: 'INFO009',
      title: 'Institute of Aquatic and Applied Sciences',
      category: 'College Departments',
      content:
          'Institute of Aquatic and Applied Sciences (IAAS)\n\n'
          'Programs offered:\n\n'
          '• Bachelor of Science in Marine Biology (BSMB)\n'
          '• Bachelor of Science in Fisheries and Aquatic Sciences (BSFAS)\n'
          '• Bachelor of Science in Food Technology (BSFT)\n'
          '• Bachelor of Science in Agroforestry (BSAF)',
    ),

    // ============================================================
    // CAMPUS OVERVIEW
    // ============================================================
    SchoolInfoModel(
      id: 'INFO010',
      title: 'Campus Overview',
      category: 'Campus',
      content:
          'The main campus of Davao del Norte State College is located in New Visayas, Panabo City, Philippines.\n\n'
          'The campus includes academic buildings, student facilities, administrative offices, learning resources, sports facilities, residential areas, and other campus facilities.',
    ),

    // ============================================================
    // OFFICIAL WEBSITE
    // ============================================================
    SchoolInfoModel(
      id: 'INFO011',
      title: 'Official School Website',
      category: 'Contact',
      content:
          'Official DNSC Website\n\n'
          'https://dnsc.edu.ph/\n\n'
          'Students may visit the official DNSC website for announcements, academic information, program offerings, admission information, forms, calendars, and other official updates.',
    ),

    // ============================================================
    // SCHOOL ADDRESS
    // ============================================================
    SchoolInfoModel(
      id: 'INFO012',
      title: 'School Address',
      category: 'Contact',
      content:
          'Davao del Norte State College\n'
          'New Visayas, Panabo City\n'
          'Davao del Norte, Philippines\n\n'
          'Telephone: +63 084-645-3064\n\n'
          'Email: president@dnsc.edu.ph',
    ),
  ];
}
