import { Router } from 'express';
import { handleDocumentExtract, handleGetDocumentTypes } from '../controllers/extractController.js';

const router = Router();

router.post('/extract', handleDocumentExtract);
router.get('/document-types', handleGetDocumentTypes);

export default router;
