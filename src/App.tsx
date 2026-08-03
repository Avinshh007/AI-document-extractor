import { useState, useEffect } from 'react';
import { DocumentTypeId, ExtractionResponse, SampleDocument, RecentExtractionItem } from './types.js';
import { Navbar } from './components/Navbar.tsx';
import { DocumentTypeSelector } from './components/DocumentTypeSelector.tsx';
import { ImageUploader } from './components/ImageUploader.tsx';
import { CameraCaptureModal } from './components/CameraCaptureModal.tsx';
import { SampleSelector } from './components/SampleSelector.tsx';
import { ExtractionResultCard } from './components/ExtractionResultCard.tsx';
import { RecentExtractionsModal } from './components/RecentExtractionsModal.tsx';
import { DOCUMENT_SCHEMAS_CLIENT } from './data/sampleDocuments.js';
import {
  FileSearch,
  Sparkles,
  Loader2,
  Trash2,
  CheckCircle2,
  AlertTriangle,
  ZoomIn,
  X,
  FileCheck,
} from 'lucide-react';

export default function App() {
  const [selectedTypeId, setSelectedTypeId] = useState<DocumentTypeId>('marks_memo');
  const [imageBase64, setImageBase64] = useState<string | null>(null);
  const [mimeType, setMimeType] = useState<string>('image/png');
  const [fileName, setFileName] = useState<string>('document.png');

  const [isCameraOpen, setIsCameraOpen] = useState(false);
  const [isRecentModalOpen, setIsRecentModalOpen] = useState(false);
  const [recentHistory, setRecentHistory] = useState<RecentExtractionItem[]>([]);
  const [isExtracting, setIsExtracting] = useState(false);
  const [extractionResult, setExtractionResult] = useState<ExtractionResponse | null>(null);
  const [errorMessage, setErrorMessage] = useState<string | null>(null);
  const [isZoomOpen, setIsZoomOpen] = useState(false);

  const currentSchema = DOCUMENT_SCHEMAS_CLIENT.find((s) => s.id === selectedTypeId);

  // Load history from localStorage on startup
  useEffect(() => {
    try {
      const saved = localStorage.getItem('doc_extract_recent_history');
      if (saved) {
        const parsed = JSON.parse(saved);
        if (Array.isArray(parsed)) {
          setRecentHistory(parsed.slice(0, 5));
        }
      }
    } catch (e) {
      console.warn('Failed to load recent history from local storage:', e);
    }
  }, []);

  const saveRecentItem = (newItem: RecentExtractionItem) => {
    setRecentHistory((prev) => {
      const filtered = prev.filter((item) => item.id !== newItem.id);
      const updated = [newItem, ...filtered].slice(0, 5);
      try {
        localStorage.setItem('doc_extract_recent_history', JSON.stringify(updated));
      } catch (e) {
        console.warn('Failed to save recent history to local storage:', e);
      }
      return updated;
    });
  };

  const handleClearHistory = () => {
    setRecentHistory([]);
    try {
      localStorage.removeItem('doc_extract_recent_history');
    } catch (e) {
      console.warn('Failed to clear recent history:', e);
    }
  };

  const handleSelectRecentItem = (item: RecentExtractionItem) => {
    setSelectedTypeId(item.documentType);
    setImageBase64(item.imageBase64);
    setFileName(item.fileName);
    setExtractionResult(item.extractionResult);
    setErrorMessage(null);
  };

  const handleImageSelected = (base64: string, type: string, name: string) => {
    setImageBase64(base64);
    setMimeType(type);
    setFileName(name);
    setExtractionResult(null);
    setErrorMessage(null);
  };

  const handleCameraCapture = (base64: string) => {
    setImageBase64(base64);
    setMimeType('image/jpeg');
    setFileName('camera_capture.jpg');
    setExtractionResult(null);
    setErrorMessage(null);
  };

  const handleSampleSelected = (sample: SampleDocument) => {
    setSelectedTypeId(sample.documentType);
    setImageBase64(sample.base64Data);
    setMimeType(sample.mimeType);
    setFileName(`${sample.title.toLowerCase().replace(/\s+/g, '_')}.png`);
    setExtractionResult(null);
    setErrorMessage(null);
  };

  const handleClearImage = () => {
    setImageBase64(null);
    setExtractionResult(null);
    setErrorMessage(null);
  };

  const handleRunExtraction = async () => {
    if (!imageBase64) {
      setErrorMessage('Please upload or capture a document image first.');
      return;
    }

    setIsExtracting(true);
    setErrorMessage(null);
    setExtractionResult(null);

    try {
      const response = await fetch('/api/extract', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          documentType: selectedTypeId,
          imageBase64,
          mimeType,
        }),
      });

      const data: ExtractionResponse = await response.json();

      if (!response.ok || !data.success) {
        throw new Error(data.error || 'Failed to extract document details.');
      }

      setExtractionResult(data);

      saveRecentItem({
        id: Date.now().toString(),
        timestamp: new Date().toISOString(),
        fileName,
        documentType: selectedTypeId,
        detectedType: data.detectedDocumentType || (currentSchema?.name ?? selectedTypeId),
        imageBase64,
        extractionResult: data,
      });
    } catch (err: any) {
      console.error('Extraction request failed:', err);
      setErrorMessage(
        err?.message || 'An error occurred while calling the document extraction service.'
      );
    } finally {
      setIsExtracting(false);
    }
  };

  return (
    <div className="min-h-screen bg-slate-50 text-slate-900 font-sans antialiased flex flex-col pb-10">
      {/* Top Navigation */}
      <Navbar
        recentCount={recentHistory.length}
        onOpenRecent={() => setIsRecentModalOpen(true)}
      />

      {/* Main Container */}
      <main className="flex-1 max-w-7xl w-full mx-auto px-4 sm:px-6 lg:px-8 py-6 space-y-6">
        {/* Document Category Selection */}
        <DocumentTypeSelector
          selectedTypeId={selectedTypeId}
          onSelectType={(id) => {
            setSelectedTypeId(id);
            if (extractionResult) setExtractionResult(null);
          }}
        />

        {/* Quick Sample Selector */}
        <SampleSelector
          selectedTypeId={selectedTypeId}
          onSelectSampleDocument={handleSampleSelected}
        />

        {/* Upload / Capture Section & Preview Side-by-Side */}
        {!extractionResult && (
          <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
            {/* Left: Upload or Preview Area */}
            <div className="lg:col-span-7 space-y-4">
              {!imageBase64 ? (
                <ImageUploader
                  onImageSelected={handleImageSelected}
                  onOpenCamera={() => setIsCameraOpen(true)}
                  onSelectSample={() => {
                    const sample = DOCUMENT_SCHEMAS_CLIENT.find((s) => s.id === selectedTypeId);
                    if (sample) {
                      import('./data/sampleDocuments.js').then((m) => {
                        const allSamples = m.getSampleDocuments();
                        const match = allSamples.find((s) => s.documentType === selectedTypeId) || allSamples[0];
                        handleSampleSelected(match);
                      });
                    }
                  }}
                />
              ) : (
                <div id="image-preview-card" className="bg-white rounded-xl border border-slate-200 p-5 shadow-xs space-y-4">
                  <div className="flex items-center justify-between border-b border-slate-100 pb-3">
                    <div className="flex items-center gap-2">
                      <FileCheck className="w-5 h-5 text-indigo-600" />
                      <div>
                        <h3 className="text-sm font-bold text-slate-900">Document Image Loaded</h3>
                        <p className="text-xs text-slate-500 font-medium">{fileName}</p>
                      </div>
                    </div>

                    <div className="flex items-center gap-2">
                      <button
                        type="button"
                        onClick={() => setIsZoomOpen(true)}
                        className="p-1.5 rounded-lg bg-slate-100 hover:bg-slate-200 text-slate-600 text-xs font-semibold inline-flex items-center gap-1 transition-colors"
                        title="Zoom Image"
                      >
                        <ZoomIn className="w-3.5 h-3.5" />
                        <span className="hidden sm:inline">Zoom</span>
                      </button>

                      <button
                        type="button"
                        onClick={handleClearImage}
                        className="p-1.5 rounded-lg bg-red-50 hover:bg-red-100 text-red-600 text-xs font-semibold inline-flex items-center gap-1 transition-colors"
                      >
                        <Trash2 className="w-3.5 h-3.5" />
                        <span className="hidden sm:inline">Change</span>
                      </button>
                    </div>
                  </div>

                  {/* Image Container */}
                  <div className="relative rounded-lg overflow-hidden bg-slate-900 border border-slate-200 flex items-center justify-center max-h-[420px]">
                    <img
                      src={imageBase64}
                      alt="Document Preview"
                      className="max-h-[400px] w-auto object-contain"
                    />
                  </div>
                </div>
              )}
            </div>

            {/* Right: Target Schema Fields & Extract Action Panel */}
            <div className="lg:col-span-5 space-y-4">
              <div className="bg-white rounded-xl border border-slate-200 p-5 shadow-xs space-y-4">
                <div className="border-b border-slate-100 pb-3">
                  <label className="text-xs font-bold text-slate-400 uppercase tracking-wider block mb-1">
                    TARGET SCHEMA
                  </label>
                  <p className="text-xs text-slate-500">
                    Gemini extracts these fields with key-value precision
                  </p>
                </div>

                {/* Target Fields Pill List */}
                <div className="space-y-2">
                  <div className="flex items-center justify-between text-xs text-slate-500">
                    <span>Document: <strong className="text-slate-800">{currentSchema?.name}</strong></span>
                    <span className="font-semibold text-indigo-600">{currentSchema?.fields.length || 0} fields</span>
                  </div>

                  <div className="flex flex-wrap gap-1.5 max-h-48 overflow-y-auto pr-1">
                    {currentSchema?.fields.map((f) => (
                      <span
                        key={f.key}
                        className="inline-flex items-center gap-1 px-2.5 py-1 rounded-md bg-slate-50 text-slate-700 text-xs font-semibold border border-slate-200"
                      >
                        <CheckCircle2 className="w-3 h-3 text-indigo-600" />
                        {f.label}
                      </span>
                    ))}
                    {currentSchema?.id === 'auto_detect' && (
                      <span className="text-xs text-indigo-700 italic bg-indigo-50/80 p-2.5 rounded-lg border border-indigo-200 w-full font-medium">
                        ✨ Auto-detect mode will dynamically identify all document attributes
                      </span>
                    )}
                  </div>
                </div>

                {/* Extract Details Button */}
                <div className="pt-2">
                  <button
                    id="extract-details-btn"
                    type="button"
                    disabled={!imageBase64 || isExtracting}
                    onClick={handleRunExtraction}
                    className={`w-full py-3.5 px-4 rounded-lg font-bold text-sm tracking-wide transition-all duration-200 flex items-center justify-center gap-2 ${
                      !imageBase64
                        ? 'bg-slate-200 text-slate-400 cursor-not-allowed'
                        : isExtracting
                        ? 'bg-indigo-700 text-white cursor-wait'
                        : 'bg-indigo-600 text-white shadow-lg shadow-indigo-200 hover:bg-indigo-700 active:scale-[0.99]'
                    }`}
                  >
                    {isExtracting ? (
                      <>
                        <Loader2 className="w-5 h-5 animate-spin text-white" />
                        <span>EXTRACTING DETAILS...</span>
                      </>
                    ) : (
                      <>
                        <FileSearch className="w-5 h-5" />
                        <span>EXTRACT DETAILS</span>
                      </>
                    )}
                  </button>

                  {!imageBase64 && (
                    <p className="text-[11px] text-slate-400 text-center mt-2">
                      Upload an image or select a sample document to start.
                    </p>
                  )}
                </div>
              </div>
            </div>
          </div>
        )}

        {/* Extraction Error Alert */}
        {errorMessage && (
          <div className="bg-red-50 border border-red-200 text-red-800 rounded-xl p-4 flex items-start gap-3 shadow-xs">
            <AlertTriangle className="w-5 h-5 text-red-600 shrink-0 mt-0.5" />
            <div className="flex-1 space-y-1">
              <h4 className="text-xs font-bold uppercase tracking-wider text-red-900">Extraction Error</h4>
              <p className="text-xs text-red-700">{errorMessage}</p>
            </div>
            <button
              type="button"
              onClick={() => setErrorMessage(null)}
              className="text-xs text-red-500 hover:text-red-700 underline"
            >
              Dismiss
            </button>
          </div>
        )}

        {/* Results Display */}
        {extractionResult && (
          <ExtractionResultCard
            result={extractionResult}
            onReset={handleClearImage}
          />
        )}
      </main>

      {/* Footer Status Bar */}
      <footer className="h-8 bg-slate-900 flex items-center justify-between px-6 text-[10px] text-slate-400 uppercase tracking-tighter sticky bottom-0 z-20">
        <div className="flex items-center gap-4">
          <span className="flex items-center gap-1.5"><span className="w-1.5 h-1.5 rounded-full bg-emerald-500"></span> Backend Online</span>
          <span>Node.js Express</span>
          <span>Gemini 3.6 Flash</span>
        </div>
        <div className="flex gap-4">
          <span>Version 1.0.4-stable</span>
          <span>&copy; DocExtract Systems</span>
        </div>
      </footer>

      {/* Camera Capture Modal */}
      <CameraCaptureModal
        isOpen={isCameraOpen}
        onClose={() => setIsCameraOpen(false)}
        onCapture={handleCameraCapture}
      />

      {/* Recent Extractions Drawer Modal */}
      <RecentExtractionsModal
        isOpen={isRecentModalOpen}
        onClose={() => setIsRecentModalOpen(false)}
        items={recentHistory}
        onSelectRecent={handleSelectRecentItem}
        onClearHistory={handleClearHistory}
      />

      {/* Zoom Image Preview Modal */}
      {isZoomOpen && imageBase64 && (
        <div className="fixed inset-0 z-50 bg-black/80 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="relative max-w-4xl w-full bg-slate-900 rounded-2xl p-4 border border-slate-800 flex flex-col items-center">
            <button
              type="button"
              onClick={() => setIsZoomOpen(false)}
              className="absolute top-3 right-3 p-2 rounded-full bg-slate-800 text-slate-300 hover:text-white"
            >
              <X className="w-5 h-5" />
            </button>
            <h4 className="text-xs font-bold text-slate-300 mb-3">{fileName}</h4>
            <img
              src={imageBase64}
              alt="Zoomed document"
              className="max-h-[80vh] w-auto object-contain rounded-lg"
            />
          </div>
        </div>
      )}
    </div>
  );
}
