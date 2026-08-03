export type DocumentTypeId = 'marks_memo' | 'auto_detect';

export interface FieldDefinition {
  key: string;
  label: string;
  description?: string;
  type?: 'string' | 'number' | 'date';
}

export interface DocumentTypeSchema {
  id: DocumentTypeId;
  name: string;
  description: string;
  icon: string;
  fields: FieldDefinition[];
  sampleImage?: string;
}

export interface ExtractionRequest {
  documentType: DocumentTypeId;
  imageBase64: string; // Base64 data string (can include data:image/... header or raw base64)
  mimeType: string;
}

export interface ExtractionResponse {
  success: boolean;
  documentType: DocumentTypeId;
  detectedDocumentType?: string;
  data: Record<string, string | number | null>;
  rawResponseText?: string;
  error?: string;
  processingTimeMs?: number;
}

export interface SampleDocument {
  id: string;
  title: string;
  documentType: DocumentTypeId;
  thumbnail: string;
  mimeType: string;
  base64Data: string;
}

export interface RecentExtractionItem {
  id: string;
  timestamp: string;
  fileName: string;
  documentType: DocumentTypeId;
  detectedType?: string;
  imageBase64: string;
  extractionResult: ExtractionResponse;
}
