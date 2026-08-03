import '../models/document_type_schema.dart';
import '../models/field_definition.dart';
import '../models/sample_document.dart';

class SampleData {
  static const List<DocumentTypeSchema> documentSchemas = [
    DocumentTypeSchema(
      id: 'marks_memo',
      name: 'Universal Educational Marks Memo',
      description:
          'Extract Student, Parent, Roll/Hall Ticket, Board/University, Course, Branch, Semester, Subject-wise Marks, CGPA & Result from any marks memo or transcript',
      icon: 'GraduationCap',
      fields: [
        FieldDefinition(key: 'studentName', label: 'Student Name'),
        FieldDefinition(key: 'fatherName', label: 'Father / Parent Name'),
        FieldDefinition(key: 'motherName', label: 'Mother Name'),
        FieldDefinition(key: 'hallTicketNumber', label: 'Roll / Hall Ticket No'),
        FieldDefinition(key: 'dateOfBirth', label: 'Date of Birth'),
        FieldDefinition(key: 'institutionName', label: 'School / College / University'),
        FieldDefinition(key: 'boardOrUniversity', label: 'Board / University Body'),
        FieldDefinition(key: 'yearOrSemester', label: 'Year / Semester / Class'),
        FieldDefinition(key: 'cgpaOrMarks', label: 'CGPA / Percentage / Marks'),
        FieldDefinition(key: 'result', label: 'Result Status'),
      ],
    ),
    DocumentTypeSchema(
      id: 'auto_detect',
      name: 'Auto Detect Document',
      description: 'Automatically identify document category (Marks Memo, Certificate, ID Card, etc.) and extract all key fields & subject tables',
      icon: 'Sparkles',
      fields: [],
    ),
  ];

  static String svgToBase64(String svgString) {
    final encoded = Uri.encodeFull(svgString)
        .replaceAll('=', '%3D')
        .replaceAll(':', '%3A')
        .replaceAll('/', '%2F');
    return 'data:image/svg+xml;charset=utf-8,$encoded';
  }

  static String generateSampleMarksMemoSvg() {
    return '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 800 1050" width="800" height="1050" style="background:#fffaf0; font-family: 'Times New Roman', Georgia, serif;">
    <rect x="20" y="20" width="760" height="1010" fill="#ffffff" stroke="#1e3a8a" stroke-width="8" rx="12"/>
    <rect x="35" y="35" width="730" height="980" fill="none" stroke="#d97706" stroke-width="3" stroke-dasharray="6,4"/>
    
    <!-- Header -->
    <text x="400" y="80" text-anchor="middle" font-size="24" font-weight="bold" fill="#1e3a8a">BOARD OF SECONDARY EDUCATION</text>
    <text x="400" y="110" text-anchor="middle" font-size="18" font-weight="bold" fill="#b45309">SECONDARY SCHOOL CERTIFICATE (10th CLASS MARKS MEMO)</text>
    <text x="400" y="135" text-anchor="middle" font-size="14" fill="#4b5563">ACADEMIC YEAR 2024 - 2025</text>
    <line x1="80" y1="150" x2="720" y2="150" stroke="#1e3a8a" stroke-width="2"/>

    <!-- Photo Placeholder & Watermark -->
    <rect x="620" y="170" width="120" height="140" fill="#f3f4f6" stroke="#9ca3af" stroke-width="2"/>
    <text x="680" y="245" text-anchor="middle" font-size="12" fill="#6b7280">STUDENT PHOTO</text>

    <!-- Student Details -->
    <g font-size="15" fill="#1f2937">
      <text x="80" y="195"><tspan font-weight="bold">STUDENT NAME:</tspan> RAHUL KUMAR</text>
      <text x="80" y="225"><tspan font-weight="bold">FATHER'S NAME:</tspan> RAMESH KUMAR</text>
      <text x="80" y="255"><tspan font-weight="bold">MOTHER'S NAME:</tspan> SITA DEVI</text>
      <text x="80" y="285"><tspan font-weight="bold">DATE OF BIRTH:</tspan> 14-08-2008 (FOURTEENTH AUGUST TWO THOUSAND EIGHT)</text>
      <text x="80" y="315"><tspan font-weight="bold">HALL TICKET NO:</tspan> 2501894231</text>
      <text x="80" y="345"><tspan font-weight="bold">SCHOOL NAME:</tspan> ST. XAVIER HIGH SCHOOL, HYDERABAD</text>
      <text x="80" y="375"><tspan font-weight="bold">BOARD:</tspan> BOARD OF SECONDARY EDUCATION, TELANGANA</text>
    </g>

    <line x1="80" y1="400" x2="720" y2="400" stroke="#e5e7eb" stroke-width="2"/>

    <!-- Subject Wise Marks Table -->
    <text x="80" y="430" font-size="16" font-weight="bold" fill="#1e3a8a">STATEMENT OF MARKS / GRADES OBTAINED</text>
    
    <table xmlns="http://www.w3.org/1999/xhtml" style="margin-left:80px; margin-top:440px; width:640px; border-collapse:collapse; font-size:14px; color:#1f2937;">
      <tr style="background-color:#f1f5f9; font-weight:bold; text-align:left;">
        <th style="border:1px solid #94a3b8; padding:8px;">Subject Code &amp; Name</th>
        <th style="border:1px solid #94a3b8; padding:8px;">Max Marks</th>
        <th style="border:1px solid #94a3b8; padding:8px;">Grade Points</th>
        <th style="border:1px solid #94a3b8; padding:8px;">Grade</th>
      </tr>
      <tr>
        <td style="border:1px solid #cbd5e1; padding:8px;">01T First Language (Telugu)</td>
        <td style="border:1px solid #cbd5e1; padding:8px;">100</td>
        <td style="border:1px solid #cbd5e1; padding:8px;">10</td>
        <td style="border:1px solid #cbd5e1; padding:8px;">A1</td>
      </tr>
      <tr style="background-color:#f8fafc;">
        <td style="border:1px solid #cbd5e1; padding:8px;">02H Second Language (Hindi)</td>
        <td style="border:1px solid #cbd5e1; padding:8px;">100</td>
        <td style="border:1px solid #cbd5e1; padding:8px;">09</td>
        <td style="border:1px solid #cbd5e1; padding:8px;">A2</td>
      </tr>
      <tr>
        <td style="border:1px solid #cbd5e1; padding:8px;">03E Third Language (English)</td>
        <td style="border:1px solid #cbd5e1; padding:8px;">100</td>
        <td style="border:1px solid #cbd5e1; padding:8px;">10</td>
        <td style="border:1px solid #cbd5e1; padding:8px;">A1</td>
      </tr>
      <tr style="background-color:#f8fafc;">
        <td style="border:1px solid #cbd5e1; padding:8px;">04M Mathematics</td>
        <td style="border:1px solid #cbd5e1; padding:8px;">100</td>
        <td style="border:1px solid #cbd5e1; padding:8px;">10</td>
        <td style="border:1px solid #cbd5e1; padding:8px;">A1</td>
      </tr>
      <tr>
        <td style="border:1px solid #cbd5e1; padding:8px;">05S General Science</td>
        <td style="border:1px solid #cbd5e1; padding:8px;">100</td>
        <td style="border:1px solid #cbd5e1; padding:8px;">09</td>
        <td style="border:1px solid #cbd5e1; padding:8px;">A2</td>
      </tr>
      <tr style="background-color:#f8fafc;">
        <td style="border:1px solid #cbd5e1; padding:8px;">06S Social Studies</td>
        <td style="border:1px solid #cbd5e1; padding:8px;">100</td>
        <td style="border:1px solid #cbd5e1; padding:8px;">10</td>
        <td style="border:1px solid #cbd5e1; padding:8px;">A1</td>
      </tr>
    </table>

    <!-- Summary Box -->
    <rect x="80" y="730" width="640" height="120" fill="#f0fdf4" stroke="#16a34a" stroke-width="2" rx="8"/>
    <text x="100" y="765" font-size="16" font-weight="bold" fill="#15803d">YEAR OF PASSING: 2025</text>
    <text x="100" y="795" font-size="18" font-weight="bold" fill="#166534">CUMULATIVE GRADE POINT AVERAGE (CGPA): 9.6</text>
    <text x="100" y="825" font-size="18" font-weight="bold" fill="#15803d">FINAL RESULT: PASS</text>

    <!-- Signatures -->
    <text x="120" y="940" font-size="13" fill="#4b5563">Headmaster Signature</text>
    <text x="540" y="940" font-size="13" fill="#4b5563">Controller of Examinations</text>
    <line x1="100" y1="925" x2="250" y2="925" stroke="#9ca3af" stroke-width="1"/>
    <line x1="520" y1="925" x2="680" y2="925" stroke="#9ca3af" stroke-width="1"/>
  </svg>''';
  }

  static List<SampleDocument> getSampleDocuments() {
    final svgData = svgToBase64(generateSampleMarksMemoSvg());
    return [
      SampleDocument(
        id: 'sample_marks_memo',
        title: '10th Class Marks Memo',
        documentType: 'marks_memo',
        mimeType: 'image/svg+xml',
        thumbnail: svgData,
        base64Data: svgData,
      ),
      SampleDocument(
        id: 'sample_marks_memo_auto',
        title: 'Sample Marksheet (Auto Detect)',
        documentType: 'auto_detect',
        mimeType: 'image/svg+xml',
        thumbnail: svgData,
        base64Data: svgData,
      ),
    ];
  }
}
