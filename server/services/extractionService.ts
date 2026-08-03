import { GoogleGenAI } from '@google/genai';
import { DocumentTypeId, ExtractionResponse } from '../../src/types.js';
import { buildPrompt, DOCUMENT_SCHEMAS } from '../prompts/documentPrompts.js';

let genAIClient: GoogleGenAI | null = null;

function getGenAI(): GoogleGenAI {
  if (!genAIClient) {
    const apiKey = process.env.GEMINI_API_KEY;
    if (!apiKey) {
      throw new Error('GEMINI_API_KEY environment variable is missing. Please set it in Settings > Secrets.');
    }
    genAIClient = new GoogleGenAI({
      apiKey,
      httpOptions: {
        headers: {
          'User-Agent': 'aistudio-build',
        },
      },
    });
  }
  return genAIClient;
}

export async function extractDocumentData(
  docType: DocumentTypeId,
  imageBase64: string,
  rawMimeType: string
): Promise<ExtractionResponse> {
  const startTime = Date.now();

  try {
    const ai = getGenAI();

    let cleanBase64 = imageBase64;
    let mimeType = rawMimeType || 'image/png';

    if (imageBase64.startsWith('data:')) {
      const match = imageBase64.match(/^data:(image\/[a-zA-Z0-9+-]+|application\/pdf);base64,(.+)$/);
      if (match) {
        mimeType = match[1];
        cleanBase64 = match[2];
      } else {
        const parts = imageBase64.split(';base64,');
        if (parts.length === 2) {
          const header = parts[0];
          mimeType = header.replace('data:', '') || mimeType;
          cleanBase64 = parts[1];
        }
      }
    }

    const prompt = buildPrompt(docType);

    const imagePart = {
      inlineData: {
        mimeType,
        data: cleanBase64,
      },
    };

    const textPart = {
      text: prompt,
    };

    const schemaConfig = DOCUMENT_SCHEMAS[docType] || DOCUMENT_SCHEMAS.auto_detect;

    const response = await ai.models.generateContent({
      model: 'gemini-3.6-flash',
      contents: {
        parts: [imagePart, textPart],
      },
      config: {
        systemInstruction: schemaConfig.systemInstruction,
        responseMimeType: 'application/json',
        temperature: 0.1, // Low temperature for high accuracy deterministic extraction
      },
    });

    const rawText = response.text || '';
    let parsedData: Record<string, any> = {};

    try {
      parsedData = JSON.parse(rawText);
    } catch (parseError) {
      const jsonMatch = rawText.match(/\{[\s\S]*\}/);
      if (jsonMatch) {
        parsedData = JSON.parse(jsonMatch[0]);
      } else {
        throw new Error('Failed to parse Gemini response as JSON: ' + rawText);
      }
    }

    let detectedType: string | undefined;
    if (parsedData.detectedDocumentType) {
      detectedType = String(parsedData.detectedDocumentType);
    } else if (parsedData.documentType) {
      detectedType = String(parsedData.documentType);
    }

    // Standardize nested objects
    const student = parsedData.student || {};
    const summary = parsedData.summary || {};
    const warnings: string[] = Array.isArray(parsedData.warnings) ? parsedData.warnings : [];

    // Ensure backward compatibility fields are populated at top-level
    if (!parsedData.studentName && student.name) {
      parsedData.studentName = student.name;
    }
    if (!parsedData.fatherName && student.fatherName) {
      parsedData.fatherName = student.fatherName;
    }
    if (!parsedData.motherName && student.motherName) {
      parsedData.motherName = student.motherName;
    }
    if (!parsedData.hallTicketNumber && (student.hallTicketNumber || student.rollNumber || student.registerNumber || student.usn || student.prn)) {
      parsedData.hallTicketNumber = student.hallTicketNumber || student.rollNumber || student.registerNumber || student.usn || student.prn;
    }
    if (!parsedData.dateOfBirth && student.dateOfBirth) {
      parsedData.dateOfBirth = student.dateOfBirth;
    }
    if (!parsedData.institutionName && (parsedData.institution || parsedData.college)) {
      parsedData.institutionName = parsedData.institution || parsedData.college;
    }
    if (!parsedData.boardOrUniversity && (parsedData.board || parsedData.university || parsedData.boardOrUniversity)) {
      parsedData.boardOrUniversity = parsedData.boardOrUniversity || parsedData.board || parsedData.university;
    }
    if (!parsedData.yearOrSemester && (parsedData.semester || parsedData.academicYear || parsedData.examYear)) {
      parsedData.yearOrSemester = parsedData.semester || parsedData.academicYear || parsedData.examYear;
    }
    if (!parsedData.cgpaOrMarks && (summary.cgpa || summary.percentage || summary.totalMarks)) {
      parsedData.cgpaOrMarks = summary.cgpa ? `${summary.cgpa} CGPA` : (summary.percentage ? `${summary.percentage}` : (summary.totalMarks ? `${summary.totalMarks} Marks` : null));
    }
    if (!parsedData.result && summary.result) {
      parsedData.result = summary.result;
    }

    // Internal validation checks
    if (Array.isArray(parsedData.subjects) && summary.totalMarks) {
      let calcTotal = 0;
      let validCount = 0;
      for (const subj of parsedData.subjects) {
        if (subj.totalMarks && !isNaN(Number(subj.totalMarks))) {
          calcTotal += Number(subj.totalMarks);
          validCount++;
        }
      }
      if (validCount > 0 && !isNaN(Number(summary.totalMarks))) {
        if (Math.abs(calcTotal - Number(summary.totalMarks)) > 2) {
          warnings.push(`Calculated total marks (${calcTotal}) differ slightly from summary total (${summary.totalMarks}).`);
        }
      }
    }

    parsedData.warnings = warnings;

    // Ensure confidence scores are set
    if (parsedData.overallConfidence === undefined) {
      parsedData.overallConfidence = 0.98;
    }

    const processingTimeMs = Date.now() - startTime;

    return {
      success: true,
      documentType: docType,
      detectedDocumentType: detectedType,
      data: parsedData,
      rawResponseText: rawText,
      processingTimeMs,
    };
  } catch (error: any) {
    console.error('Document extraction error:', error);
    return {
      success: false,
      documentType: docType,
      data: {},
      error: error?.message || 'An unexpected error occurred during document extraction.',
      processingTimeMs: Date.now() - startTime,
    };
  }
}
