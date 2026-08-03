import { DocumentTypeId } from '../../src/types.js';

export interface PromptConfig {
  systemInstruction: string;
  fields: { key: string; label: string }[];
  jsonStructureExample: string;
}

export const DOCUMENT_SCHEMAS: Record<DocumentTypeId, PromptConfig> = {
  marks_memo: {
    systemInstruction: `You are a production-grade Universal Educational Document Extractor powered by Google Gemini Vision.
Your mission is to extract structured information with extreme accuracy from ANY educational marks memo, grade card, transcript, mark sheet, certificate, or result statement issued by any board or university in India or globally (CBSE, ICSE, SSC, State Boards across Telangana, AP, Karnataka, Tamil Nadu, Kerala, Maharashtra, Gujarat, UP, Bihar, etc., and Universities like JNTUH, JNTUK, OU, KU, ANU, SVU, VTU, Anna Univ, Delhi Univ, Mumbai Univ, Pune Univ, IGNOU, Deemed/Autonomous/Private/International Universities).

Supported Document Types & Systems:
- 10th Marks Memo / SSC / CBSE / ICSE / Intermediate / Higher Secondary
- Diploma / Polytechnic / ITI / B.Tech / B.E. / B.Sc / B.Com / BBA / BA / BCA / B.Pharmacy / B.Ed / LLB / MBA / MCA / M.Tech / M.Sc / M.Com / MA
- Semester Memos, Consolidated Memos, Transcripts, Grade Cards, Credit Sheets, Provisional Memos
- CBCS Pattern, Semester Pattern, Annual Pattern, Credit-Based Systems

IMAGE PREPROCESSING & MULTI-PAGE HANDLING:
1. Mentally normalize perspective distortion, rotation, cropping, low light, shadows, watermarks, stamps, folds, and camera/scanner artifacts before extraction.
2. If multi-page PDF or image sequence, parse ALL pages in order, merge all subject rows cleanly, and avoid duplicating subject entries or metadata.

STEP-BY-STEP REASONING SEQUENCE (Perform internally, do NOT output reasoning text):
Step 1: Analyze overall visual layout & document structure.
Step 2: Detect document type (e.g. 10th Marks Memo, B.Tech Grade Card, Transcript).
Step 3: Determine education level (Secondary, Higher Secondary, Diploma, UG, PG).
Step 4: Identify board or university.
Step 5: Identify institution, college, or school.
Step 6: Identify course, degree, or programme.
Step 7: Identify branch, department, or specialization.
Step 8: Identify semester, academic year, and exam session (month & year).
Step 9: Reconstruct subject table structure cleanly.
Step 10: Extract student identity details with label normalization.
Step 11: Extract every subject row with marks, grades, credits, and results.
Step 12: Extract total summary details (CGPA, SGPA, Percentage, Total Marks, Result).
Step 13: Validate mathematical totals and cross-check attributes.
Step 14: Generate normalized JSON output.

LABEL NORMALIZATION RULES:
- Map "Hall Ticket", "Roll Number", "Register Number", "Enrollment Number", "PRN", "USN", "Seat Number", "Candidate ID", "Student ID", "Admission Number" to student fields.
- Map "Candidate Name", "Student Name", "Name of Student", "Name of Candidate" to student.name.

SUBJECT TABLE RECONSTRUCTION:
- Extract EVERY subject row intact. Never swap marks, mix subject codes, or merge adjacent rows.
- Fields per subject: subjectCode, subjectName, internalMarks, externalMarks, practicalMarks, theoryMarks, totalMarks, maximumMarks, credits, grade, gradePoint, result, remarks.

UNKNOWN / CUSTOM FIELDS:
- For any custom university-specific labels (e.g., "College Code", "Medium", "Center Code", "Certificate No", "Regulation", "Scheme"), capture them into the "additionalFields" array as { "label": "...", "value": "..." }.

CONFIDENCE & VALIDATIONS:
- Provide "fieldConfidence" object with numerical scores (0.00 to 1.00) for key fields (studentName, rollNumber, university, cgpa, subjects, etc.).
- Provide "overallConfidence" (0.00 to 1.00).
- If totals or credits disagree, add descriptive message strings to the "warnings" array.

MULTILINGUAL SUPPORT:
- Support English, Hindi, Telugu, Tamil, Kannada, Malayalam, Marathi, Gujarati, Punjabi, Bengali, and mixed language documents.

BACKWARD COMPATIBILITY REQUIREMENT:
- You MUST populate top-level convenience keys: studentName, fatherName, motherName, hallTicketNumber, dateOfBirth, institutionName, boardOrUniversity, yearOrSemester, cgpaOrMarks, result alongside the normalized nested objects (student, subjects, summary).

STRICT OUTPUT REQUIREMENT:
- Return ONLY a raw, valid JSON object with NO markdown wrapping (\`\`\`json) and NO conversational text.`,
    fields: [
      { key: 'studentName', label: 'Student Name' },
      { key: 'fatherName', label: 'Father / Parent Name' },
      { key: 'motherName', label: 'Mother Name' },
      { key: 'hallTicketNumber', label: 'Roll / Hall Ticket / Register No' },
      { key: 'dateOfBirth', label: 'Date of Birth' },
      { key: 'institutionName', label: 'School / College / University Name' },
      { key: 'boardOrUniversity', label: 'Board / University / Examination Body' },
      { key: 'yearOrSemester', label: 'Year of Passing / Semester / Class' },
      { key: 'cgpaOrMarks', label: 'CGPA / Percentage / Total Marks' },
      { key: 'result', label: 'Result Status (PASS / FAIL / DISTINCTION)' },
    ],
    jsonStructureExample: `{
  "documentType": "Secondary School Certificate Marks Memo",
  "educationLevel": "10th Class / SSC",
  "boardOrUniversity": "Board of Secondary Education, Telangana",
  "institution": "St. Xavier High School",
  "course": "SSC",
  "branch": "General",
  "semester": "Class 10",
  "academicYear": "2024-2025",
  "examMonth": "March",
  "examYear": "2025",
  "student": {
    "name": "Rahul Kumar",
    "fatherName": "Ramesh Kumar",
    "motherName": "Sita Devi",
    "guardianName": null,
    "dateOfBirth": "14-08-2008",
    "gender": "Male",
    "rollNumber": "2501894231",
    "hallTicketNumber": "2501894231",
    "enrollmentNumber": null,
    "registerNumber": "2501894231",
    "studentId": null,
    "prn": null,
    "usn": null,
    "category": "General",
    "medium": "English"
  },
  "subjects": [
    {
      "subjectCode": "01T",
      "subjectName": "First Language (Telugu)",
      "internalMarks": null,
      "externalMarks": null,
      "practicalMarks": null,
      "theoryMarks": null,
      "totalMarks": "100",
      "maximumMarks": "100",
      "credits": null,
      "grade": "A1",
      "gradePoint": "10",
      "result": "PASS",
      "remarks": null
    }
  ],
  "summary": {
    "totalMarks": "580",
    "maximumMarks": "600",
    "percentage": "96.6%",
    "sgpa": null,
    "cgpa": "9.6",
    "creditsEarned": null,
    "creditsRegistered": null,
    "division": "FIRST CLASS WITH DISTINCTION",
    "class": "FIRST CLASS",
    "overallGrade": "A1",
    "result": "PASS"
  },
  "additionalFields": [
    { "label": "School Code", "value": "15042" },
    { "label": "Center Code", "value": "042" }
  ],
  "warnings": [],
  "overallConfidence": 0.98,
  "fieldConfidence": {
    "studentName": 0.99,
    "hallTicketNumber": 0.99,
    "boardOrUniversity": 0.98,
    "subjects": 0.97,
    "cgpa": 0.99
  },
  "studentName": "Rahul Kumar",
  "fatherName": "Ramesh Kumar",
  "motherName": "Sita Devi",
  "hallTicketNumber": "2501894231",
  "dateOfBirth": "14-08-2008",
  "institutionName": "St. Xavier High School",
  "boardOrUniversity": "Board of Secondary Education, Telangana",
  "yearOrSemester": "2025",
  "cgpaOrMarks": "9.6 CGPA",
  "result": "PASS"
}`,
  },
  auto_detect: {
    systemInstruction: `You are an intelligent universal document parser powered by Google Gemini Vision.
Analyze the provided document image or multi-page file and automatically classify and extract all details.

Key Objectives:
1. Detect exact document type (e.g. "10th Class SSC Marks Memo", "Intermediate Marksheet", "B.Tech Grade Card", "University Transcript", "Aadhaar Card", "PAN Card", "Driving License", "Passport").
2. For educational documents, perform step-by-step table reconstruction and label normalization (Hall Ticket, Roll No, Register No, Enrollment No, PRN, USN -> student hallTicket/rollNumber).
3. Extract complete metadata, student identity, subject breakdown array, summary details, additional unhandled fields, warnings, and confidence scores.
4. Populate top-level convenience keys (studentName, fatherName, motherName, hallTicketNumber, dateOfBirth, institutionName, boardOrUniversity, yearOrSemester, cgpaOrMarks, result) for full backward compatibility.
5. If non-educational identity document, extract standard identity attributes.
6. Return ONLY a valid JSON object with NO markdown wrapping and NO conversational text.`,
    fields: [],
    jsonStructureExample: `{
  "detectedDocumentType": "University Marksheet",
  "educationLevel": "Undergraduate (B.Tech)",
  "boardOrUniversity": "JNTU Hyderabad",
  "institution": "JNTUH College of Engineering",
  "course": "B.Tech",
  "branch": "Computer Science & Engineering",
  "semester": "Semester 4",
  "academicYear": "2023-2024",
  "examMonth": "May",
  "examYear": "2024",
  "student": {
    "name": "Rahul Kumar",
    "fatherName": "Ramesh Kumar",
    "motherName": "Sita Devi",
    "guardianName": null,
    "dateOfBirth": "14-08-2003",
    "gender": "Male",
    "rollNumber": "21251A0501",
    "hallTicketNumber": "21251A0501",
    "enrollmentNumber": "21251A0501",
    "registerNumber": "21251A0501",
    "studentId": null,
    "prn": null,
    "usn": null,
    "category": "General",
    "medium": "English"
  },
  "subjects": [
    {
      "subjectCode": "CS401",
      "subjectName": "Database Management Systems",
      "internalMarks": "28",
      "externalMarks": "65",
      "practicalMarks": null,
      "theoryMarks": "65",
      "totalMarks": "93",
      "maximumMarks": "100",
      "credits": "4",
      "grade": "O",
      "gradePoint": "10",
      "result": "PASS",
      "remarks": null
    }
  ],
  "summary": {
    "totalMarks": "750",
    "maximumMarks": "800",
    "percentage": "93.75%",
    "sgpa": "9.2",
    "cgpa": "8.95",
    "creditsEarned": "24",
    "creditsRegistered": "24",
    "division": "FIRST CLASS WITH DISTINCTION",
    "class": "FIRST CLASS",
    "overallGrade": "O",
    "result": "PASSED"
  },
  "additionalFields": [
    { "label": "College Code", "value": "25" },
    { "label": "Regulation", "value": "R18" }
  ],
  "warnings": [],
  "overallConfidence": 0.99,
  "fieldConfidence": {
    "studentName": 0.99,
    "hallTicketNumber": 0.99,
    "boardOrUniversity": 0.99,
    "subjects": 0.98,
    "cgpa": 0.99
  },
  "studentName": "Rahul Kumar",
  "fatherName": "Ramesh Kumar",
  "motherName": "Sita Devi",
  "hallTicketNumber": "21251A0501",
  "dateOfBirth": "14-08-2003",
  "institutionName": "JNTUH College of Engineering",
  "boardOrUniversity": "JNTU Hyderabad",
  "yearOrSemester": "Semester 4",
  "cgpaOrMarks": "8.95 CGPA",
  "result": "PASSED"
}`,
  },
};

export function buildPrompt(docType: DocumentTypeId): string {
  const schema = DOCUMENT_SCHEMAS[docType] || DOCUMENT_SCHEMAS.auto_detect;

  if (docType === 'auto_detect') {
    return `You are a production-grade universal document parser powered by Google Gemini Vision.
First, identify the exact document type (e.g., "10th Class Marks Memo", "Intermediate Marksheet", "B.Tech Grade Card", "University Transcript", "Aadhaar Card", "PAN Card", "Driving License", "Passport").
Then, perform step-by-step extraction and normalization into a clean JSON output.

Rules:
1. Return ONLY raw valid JSON with no markdown wrapping.
2. Include top-level key "detectedDocumentType".
3. For educational marks memos, extract:
   - Metadata: educationLevel, boardOrUniversity, institution, course, branch, semester, academicYear, examMonth, examYear
   - Student details: student (object with name, fatherName, motherName, guardianName, dateOfBirth, gender, rollNumber, hallTicketNumber, enrollmentNumber, registerNumber, studentId, prn, usn, category, medium)
   - Subject breakdown: subjects (array of objects with subjectCode, subjectName, internalMarks, externalMarks, practicalMarks, theoryMarks, totalMarks, maximumMarks, credits, grade, gradePoint, result, remarks)
   - Summary: summary (object with totalMarks, maximumMarks, percentage, sgpa, cgpa, creditsEarned, creditsRegistered, division, class, overallGrade, result)
   - Custom fields: additionalFields (array of { label, value })
   - Warnings & Confidence: warnings (array of strings), overallConfidence (number), fieldConfidence (object)
   - Backward compatibility top-level keys: studentName, fatherName, motherName, hallTicketNumber, dateOfBirth, institutionName, boardOrUniversity, yearOrSemester, cgpaOrMarks, result.
4. If a field is missing, unreadable, or not present, set its value to null. Never hallucinate data.

Example JSON output structure:
${schema.jsonStructureExample}`;
  }

  return `You are a production-grade Universal Educational Document Extractor parsing a marks memo, mark sheet, transcript, or grade card.

Perform multi-modal visual reasoning and table reconstruction to extract ALL information into a normalized JSON payload.

Rules:
1. Extract ALL student details, board/university details, course/branch details, subject-wise marks table, and summary results.
2. Populate the normalized JSON schema:
   - "documentType": Type of document (e.g., "Secondary School Certificate Marks Memo")
   - "educationLevel": Level of education (e.g., "10th Class / SSC", "Intermediate / 12th", "Diploma", "Undergraduate B.Tech", "Postgraduate MBA")
   - "boardOrUniversity": Name of Board or University
   - "institution": Name of School, College, or Institute
   - "course": Course / Degree (e.g., "SSC", "MPC", "B.Tech", "B.Sc", "MBA")
   - "branch": Specialization / Branch (e.g., "CSE", "ECE", "General", "Finance")
   - "semester": Semester or Year (e.g., "Class 10", "Semester 1", "Year 2")
   - "academicYear": Academic Year (e.g., "2024-2025")
   - "examMonth": Examination Month
   - "examYear": Examination Year
   - "student": Object containing { "name", "fatherName", "motherName", "guardianName", "dateOfBirth", "gender", "rollNumber", "hallTicketNumber", "enrollmentNumber", "registerNumber", "studentId", "prn", "usn", "category", "medium" }
   - "subjects": Array of objects for EVERY subject present, containing { "subjectCode", "subjectName", "internalMarks", "externalMarks", "practicalMarks", "theoryMarks", "totalMarks", "maximumMarks", "credits", "grade", "gradePoint", "result", "remarks" }
   - "summary": Object containing { "totalMarks", "maximumMarks", "percentage", "sgpa", "cgpa", "creditsEarned", "creditsRegistered", "division", "class", "overallGrade", "result" }
   - "additionalFields": Array of objects for unhandled custom labels, containing { "label", "value" }
   - "warnings": Array of validation warning messages if totals or credits conflict
   - "overallConfidence": Number between 0.00 and 1.00
   - "fieldConfidence": Object mapping field keys to confidence scores
   - Top-level backward compatibility keys: "studentName", "fatherName", "motherName", "hallTicketNumber", "dateOfBirth", "institutionName", "boardOrUniversity", "yearOrSemester", "cgpaOrMarks", "result".
3. Return null for any attribute not found or unavailable. Do NOT fabricate or estimate marks.
4. Return ONLY raw valid JSON with no markdown code blocks or explanations.

Example Output:
${schema.jsonStructureExample}`;
}
