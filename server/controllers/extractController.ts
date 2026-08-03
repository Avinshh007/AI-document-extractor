import { Request, Response } from 'express';
import { DocumentTypeId } from '../../src/types.js';
import { extractDocumentData } from '../services/extractionService.js';
import { DOCUMENT_SCHEMAS } from '../prompts/documentPrompts.js';

export async function handleDocumentExtract(req: Request, res: Response) {
  try {
    const { documentType, imageBase64, mimeType } = req.body || {};

    if (!imageBase64) {
      return res.status(400).json({
        success: false,
        error: 'Image data is required (imageBase64).',
      });
    }

    const docType: DocumentTypeId = documentType && DOCUMENT_SCHEMAS[documentType as DocumentTypeId]
      ? (documentType as DocumentTypeId)
      : 'auto_detect';

    const result = await extractDocumentData(docType, imageBase64, mimeType || 'image/png');

    if (!result.success) {
      return res.status(500).json(result);
    }

    return res.json(result);
  } catch (error: any) {
    console.error('Extraction controller error:', error);
    return res.status(500).json({
      success: false,
      error: error?.message || 'Failed to process document extraction request.',
    });
  }
}

export function handleGetDocumentTypes(_req: Request, res: Response) {
  const documentTypes = Object.entries(DOCUMENT_SCHEMAS).map(([id, schema]) => ({
    id,
    fields: schema.fields,
    jsonStructureExample: schema.jsonStructureExample,
  }));

  return res.json({
    success: true,
    documentTypes,
  });
}
