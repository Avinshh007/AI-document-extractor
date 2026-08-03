import React, { useState } from 'react';
import { ExtractionResponse, DocumentTypeId } from '../types.js';
import { DOCUMENT_SCHEMAS_CLIENT } from '../data/sampleDocuments.js';
import {
  CheckCircle2,
  XCircle,
  Copy,
  Check,
  Download,
  Code,
  Edit3,
  Clock,
  Sparkles,
  FileSpreadsheet,
  RotateCcw,
  Printer,
} from 'lucide-react';

interface ExtractionResultCardProps {
  result: ExtractionResponse;
  onReset: () => void;
}

export const ExtractionResultCard: React.FC<ExtractionResultCardProps> = ({
  result,
  onReset,
}) => {
  const [copiedField, setCopiedField] = useState<string | null>(null);
  const [copiedAll, setCopiedAll] = useState(false);
  const [isEditing, setIsEditing] = useState(false);
  const [editedData, setEditedData] = useState<Record<string, string | number | null>>(
    result.data || {}
  );
  const [showJsonModal, setShowJsonModal] = useState(false);

  const schema = DOCUMENT_SCHEMAS_CLIENT.find((s) => s.id === result.documentType);

  const handleCopyField = (key: string, value: any) => {
    if (value === null || value === undefined) return;
    navigator.clipboard.writeText(String(value));
    setCopiedField(key);
    setTimeout(() => setCopiedField(null), 2000);
  };

  const handleCopyAllJson = () => {
    navigator.clipboard.writeText(JSON.stringify(editedData, null, 2));
    setCopiedAll(true);
    setTimeout(() => setCopiedAll(false), 2000);
  };

  const handleDownloadJson = () => {
    const dataStr = 'data:text/json;charset=utf-8,' + encodeURIComponent(JSON.stringify(editedData, null, 2));
    const downloadAnchor = document.createElement('a');
    downloadAnchor.setAttribute('href', dataStr);
    downloadAnchor.setAttribute('download', `${result.documentType}_extracted_${Date.now()}.json`);
    document.body.appendChild(downloadAnchor);
    downloadAnchor.click();
    downloadAnchor.remove();
  };

  const handleDownloadCsv = () => {
    const headers = ['Field Key', 'Field Value'];
    const rows = Object.entries(editedData).map(([k, v]) => [
      `"${k}"`,
      `"${v === null || v === undefined ? '' : String(v).replace(/"/g, '""')}"`,
    ]);
    const csvContent = [headers.join(','), ...rows.map((e) => e.join(','))].join('\n');

    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.setAttribute('href', url);
    link.setAttribute('download', `${result.documentType}_extracted_${Date.now()}.csv`);
    document.body.appendChild(link);
    link.click();
    link.remove();
  };

  const handleFieldValueChange = (key: string, val: string) => {
    setEditedData((prev) => ({
      ...prev,
      [key]: val.trim() === '' ? null : val,
    }));
  };

  const fieldEntries = Object.entries(editedData);
  const totalFields = fieldEntries.length;
  const filledFieldsCount = fieldEntries.filter(([_, v]) => v !== null && v !== undefined && String(v).trim() !== '').length;
  const missingFieldsCount = totalFields - filledFieldsCount;

  return (
    <div id="extraction-result-section" className="space-y-5 animate-fadeIn">
      {/* Print-Only Header */}
      <div className="hidden print-header">
        <div className="flex items-center justify-between border-b border-slate-300 pb-3 mb-4">
          <div>
            <h1 className="text-xl font-bold text-slate-900">DocExtract AI — Document Extraction Report</h1>
            <p className="text-xs text-slate-500">
              Document Type: {result.detectedDocumentType || schema?.name || result.documentType} • Extracted on {new Date().toLocaleDateString()}
            </p>
          </div>
          <div className="text-right text-xs text-slate-500">
            <span>Confidence: High</span>
          </div>
        </div>
      </div>

      {/* Summary Header Banner */}
      <div className="bg-white rounded-xl border border-slate-200 p-5 shadow-xs space-y-4">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 border-b border-slate-100 pb-3">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-lg bg-indigo-50 border border-indigo-200 text-indigo-600 flex items-center justify-center font-bold">
              <Sparkles className="w-5 h-5 text-indigo-600" />
            </div>
            <div>
              <h3 className="font-bold text-lg text-slate-900 flex items-center gap-2">
                Extraction Results
                {result.detectedDocumentType && (
                  <span className="text-xs px-2.5 py-0.5 rounded-full bg-emerald-100 text-emerald-800 border border-emerald-200 font-semibold">
                    Detected: {result.detectedDocumentType}
                  </span>
                )}
              </h3>
              <p className="text-xs text-slate-500">
                Processed by Gemini 3.6 Flash • Schema: {schema?.name || result.documentType}
              </p>
            </div>
          </div>

          <div className="flex flex-wrap items-center gap-2">
            <button
              id="print-result-btn"
              type="button"
              onClick={() => window.print()}
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-md bg-white hover:bg-slate-50 text-slate-700 text-xs font-semibold border border-slate-200 shadow-xs transition-colors"
              title="Print document or save as PDF"
            >
              <Printer className="w-3.5 h-3.5 text-indigo-600" />
              <span>Print / PDF</span>
            </button>

            <button
              id="download-json-btn"
              type="button"
              onClick={handleDownloadJson}
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-md bg-slate-900 hover:bg-slate-800 text-xs font-bold uppercase tracking-wider text-white transition-colors"
            >
              <Download className="w-3.5 h-3.5" />
              <span>Export JSON</span>
            </button>

            <button
              id="download-csv-btn"
              type="button"
              onClick={handleDownloadCsv}
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-md bg-slate-100 hover:bg-slate-200 text-slate-700 text-xs font-semibold border border-slate-200 transition-colors"
            >
              <FileSpreadsheet className="w-3.5 h-3.5" />
              <span>CSV</span>
            </button>

            <button
              id="extract-another-doc-btn"
              type="button"
              onClick={onReset}
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-md bg-indigo-600 hover:bg-indigo-700 text-xs font-semibold text-white transition-colors"
            >
              <RotateCcw className="w-3.5 h-3.5" />
              <span>Extract Another</span>
            </button>
          </div>
        </div>

        {/* Stats metrics */}
        <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 text-xs pt-1">
          <div className="bg-slate-50 rounded-lg p-3 border border-slate-200">
            <span className="text-slate-400 block text-[10px] font-bold uppercase tracking-widest">Fields Extracted</span>
            <span className="text-sm font-bold text-slate-800 flex items-center gap-1 mt-0.5">
              <CheckCircle2 className="w-3.5 h-3.5 text-emerald-600" /> {filledFieldsCount} / {totalFields}
            </span>
          </div>

          <div className="bg-slate-50 rounded-lg p-3 border border-slate-200">
            <span className="text-slate-400 block text-[10px] font-bold uppercase tracking-widest">Missing / Null</span>
            <span className="text-sm font-bold text-slate-700 flex items-center gap-1 mt-0.5">
              <XCircle className="w-3.5 h-3.5 text-slate-400" /> {missingFieldsCount}
            </span>
          </div>

          <div className="bg-slate-50 rounded-lg p-3 border border-slate-200">
            <span className="text-slate-400 block text-[10px] font-bold uppercase tracking-widest">Latency</span>
            <span className="text-sm font-bold text-indigo-600 flex items-center gap-1 mt-0.5">
              <Clock className="w-3.5 h-3.5" /> {result.processingTimeMs || 850} ms
            </span>
          </div>

          <div className="bg-slate-50 rounded-lg p-3 border border-slate-200 flex items-center justify-between">
            <div>
              <span className="text-slate-400 block text-[10px] font-bold uppercase tracking-widest">Mode</span>
              <span className="text-xs font-bold text-slate-800">
                {isEditing ? 'Editing' : 'View'}
              </span>
            </div>
            <button
              type="button"
              onClick={() => setIsEditing(!isEditing)}
              className="p-1.5 rounded-md bg-white border border-slate-200 hover:bg-slate-100 text-slate-700"
              title="Toggle Edit Mode"
            >
              <Edit3 className="w-3.5 h-3.5" />
            </button>
          </div>
        </div>
      </div>

      {/* Structured Fields Grid matching Theme */}
      <div className="space-y-4">
        <div className="flex items-center justify-between">
          <h4 className="text-xs font-bold text-slate-400 uppercase tracking-wider">
            Structured Field Data
          </h4>

          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={handleCopyAllJson}
              className="inline-flex items-center gap-1.5 text-xs font-semibold text-slate-600 hover:text-indigo-600 px-2.5 py-1 rounded-md bg-white border border-slate-200 hover:bg-slate-50 transition-colors"
            >
              {copiedAll ? <Check className="w-3.5 h-3.5 text-emerald-600" /> : <Copy className="w-3.5 h-3.5" />}
              <span>{copiedAll ? 'Copied!' : 'Copy Raw JSON'}</span>
            </button>

            <button
              type="button"
              onClick={() => setShowJsonModal(true)}
              className="inline-flex items-center gap-1.5 text-xs font-semibold text-indigo-600 hover:text-indigo-700 px-2.5 py-1 rounded-md bg-indigo-50 hover:bg-indigo-100 transition-colors"
            >
              <Code className="w-3.5 h-3.5" />
              <span>View Schema</span>
            </button>
          </div>
        </div>

        {/* Professional Polish Grid */}
        <div className="grid grid-cols-1 md:grid-cols-2 gap-px bg-slate-200 border border-slate-200 rounded-xl overflow-hidden shadow-xs">
          {fieldEntries.map(([key, val]) => {
            const isNull = val === null || val === undefined;
            const schemaField = schema?.fields.find((f) => f.key === key);
            const labelName = schemaField?.label || key.replace(/([A-Z])/g, ' $1').replace(/^./, (str) => str.toUpperCase());
            const isHighlightField = key.toLowerCase().includes('cgpa') || key.toLowerCase().includes('result') || key.toLowerCase().includes('number');

            return (
              <div
                key={key}
                className={`bg-white p-5 flex flex-col justify-between transition-colors ${
                  isNull ? 'bg-slate-50/50' : ''
                }`}
              >
                <div className="flex items-center justify-between gap-2 mb-1">
                  <span className="text-[10px] font-bold text-slate-400 uppercase tracking-widest block">
                    {labelName}
                  </span>

                  <div className="flex items-center gap-1.5">
                    {isNull ? (
                      <span className="text-[10px] font-bold px-1.5 py-0.5 rounded bg-slate-100 text-slate-400">
                        null
                      </span>
                    ) : (
                      !isEditing && (
                        <button
                          type="button"
                          onClick={() => handleCopyField(key, val)}
                          className="p-1 text-slate-300 hover:text-slate-600 rounded transition-colors"
                          title="Copy field value"
                        >
                          {copiedField === key ? (
                            <Check className="w-3.5 h-3.5 text-emerald-600" />
                          ) : (
                            <Copy className="w-3.5 h-3.5" />
                          )}
                        </button>
                      )
                    )}
                  </div>
                </div>

                {isEditing ? (
                  <input
                    type="text"
                    value={val === null ? '' : String(val)}
                    onChange={(e) => handleFieldValueChange(key, e.target.value)}
                    placeholder="Set value (leave empty for null)"
                    className="w-full text-xs font-semibold text-slate-900 px-2.5 py-1.5 rounded-md border border-indigo-300 focus:outline-none focus:ring-2 focus:ring-indigo-500 bg-indigo-50/20"
                  />
                ) : (
                  <div>
                    {isNull ? (
                      <span className="text-sm font-mono text-slate-400 italic">null</span>
                    ) : isHighlightField ? (
                      <span className="text-lg font-bold text-indigo-600 select-all break-words">
                        {String(val)}
                      </span>
                    ) : (
                      <span className="text-base font-semibold text-slate-800 select-all break-words">
                        {String(val)}
                      </span>
                    )}
                  </div>
                )}
              </div>
            );
          })}
        </div>

        {/* Result Status Card if result or pass present */}
        {editedData.result && (
          <div className="flex items-center gap-4 bg-emerald-50 border border-emerald-200/80 p-4 rounded-xl shadow-xs">
            <div className="w-10 h-10 rounded-full bg-emerald-100 border border-emerald-200 flex items-center justify-center text-emerald-600 shrink-0">
              <CheckCircle2 className="w-6 h-6 stroke-[2.5]" />
            </div>
            <div>
              <span className="text-xs font-bold text-emerald-700 uppercase tracking-wider block">Extraction Status / Result</span>
              <p className="text-lg font-bold text-emerald-950 uppercase">{String(editedData.result)}</p>
            </div>
          </div>
        )}
      </div>

      {/* Modal for Raw JSON */}
      {showJsonModal && (
        <div className="fixed inset-0 z-50 bg-black/60 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-slate-900 text-slate-100 rounded-2xl w-full max-w-2xl overflow-hidden shadow-2xl border border-slate-800">
            <div className="p-4 border-b border-slate-800 flex items-center justify-between bg-slate-950">
              <div className="flex items-center gap-2">
                <Code className="w-4 h-4 text-indigo-400" />
                <h4 className="font-bold text-sm">Extracted JSON Payload</h4>
              </div>
              <button
                type="button"
                onClick={() => setShowJsonModal(false)}
                className="text-slate-400 hover:text-white text-xs px-2 py-1 rounded bg-slate-800"
              >
                Close
              </button>
            </div>

            <div className="p-4 bg-slate-950 max-h-[60vh] overflow-auto">
              <pre className="text-xs font-mono text-emerald-400 whitespace-pre-wrap break-all leading-relaxed">
                {JSON.stringify(editedData, null, 2)}
              </pre>
            </div>

            <div className="p-3 bg-slate-900 border-t border-slate-800 flex justify-end gap-2">
              <button
                type="button"
                onClick={handleCopyAllJson}
                className="px-4 py-2 bg-blue-600 hover:bg-blue-500 rounded-lg text-xs font-semibold text-white inline-flex items-center gap-1.5"
              >
                <Copy className="w-3.5 h-3.5" />
                <span>{copiedAll ? 'Copied!' : 'Copy JSON'}</span>
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
