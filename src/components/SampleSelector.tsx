import React from 'react';
import { getSampleDocuments } from '../data/sampleDocuments.js';
import { SampleDocument, DocumentTypeId } from '../types.js';
import { Sparkles } from 'lucide-react';

interface SampleSelectorProps {
  onSelectSampleDocument: (sample: SampleDocument) => void;
  selectedTypeId: DocumentTypeId;
}

export const SampleSelector: React.FC<SampleSelectorProps> = ({
  onSelectSampleDocument,
  selectedTypeId,
}) => {
  const samples = getSampleDocuments();

  return (
    <div id="sample-documents-selector" className="bg-amber-50/60 rounded-2xl border border-amber-200/80 p-4 space-y-3">
      <div className="flex items-center justify-between">
        <h3 className="text-xs font-bold text-amber-900 flex items-center gap-1.5 uppercase tracking-wider">
          <Sparkles className="w-3.5 h-3.5 text-amber-600" />
          Quick Test Sample Documents
        </h3>
        <span className="text-[11px] text-amber-700">Click to instantly test Gemini extraction</span>
      </div>

      <div className="grid grid-cols-2 sm:grid-cols-5 gap-2.5">
        {samples.map((sample) => {
          const isMatchingType = sample.documentType === selectedTypeId;
          return (
            <button
              key={sample.id}
              id={`sample-btn-${sample.id}`}
              type="button"
              onClick={() => onSelectSampleDocument(sample)}
              className={`p-2.5 rounded-xl border text-left transition-all duration-200 flex flex-col items-center text-center group ${
                isMatchingType
                  ? 'bg-amber-100/80 border-amber-400 shadow-xs ring-1 ring-amber-400'
                  : 'bg-white border-amber-200/80 hover:border-amber-300 hover:bg-amber-50'
              }`}
            >
              <div className="w-full h-16 rounded-lg bg-slate-100 overflow-hidden mb-2 border border-slate-200 flex items-center justify-center">
                <img
                  src={sample.thumbnail}
                  alt={sample.title}
                  className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-200"
                />
              </div>
              <span className="text-xs font-bold text-slate-800 line-clamp-1">{sample.title}</span>
              <span className="text-[10px] text-amber-700 font-medium mt-0.5">Test Sample</span>
            </button>
          );
        })}
      </div>
    </div>
  );
};
