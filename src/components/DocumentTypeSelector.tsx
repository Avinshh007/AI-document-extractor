import React from 'react';
import { DocumentTypeId } from '../types.js';
import { DOCUMENT_SCHEMAS_CLIENT } from '../data/sampleDocuments.js';
import { GraduationCap, CreditCard, IdCard, Car, FileText, Sparkles, Check } from 'lucide-react';

interface DocumentTypeSelectorProps {
  selectedTypeId: DocumentTypeId;
  onSelectType: (id: DocumentTypeId) => void;
}

const ICON_MAP: Record<string, React.ReactNode> = {
  GraduationCap: <GraduationCap className="w-5 h-5" />,
  CreditCard: <CreditCard className="w-5 h-5" />,
  IdCard: <IdCard className="w-5 h-5" />,
  Car: <Car className="w-5 h-5" />,
  FileText: <FileText className="w-5 h-5" />,
  Sparkles: <Sparkles className="w-5 h-5" />,
};

export const DocumentTypeSelector: React.FC<DocumentTypeSelectorProps> = ({
  selectedTypeId,
  onSelectType,
}) => {
  return (
    <div id="document-type-selector" className="space-y-2">
      <div className="flex items-center justify-between">
        <label className="text-xs font-bold text-slate-400 uppercase tracking-wider flex items-center gap-2">
          DOCUMENT TYPE
        </label>
        <span className="text-xs text-slate-500 font-medium">
          Select Extraction Schema
        </span>
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 max-w-3xl">
        {DOCUMENT_SCHEMAS_CLIENT.map((doc) => {
          const isSelected = selectedTypeId === doc.id;
          return (
            <button
              key={doc.id}
              id={`doc-type-btn-${doc.id}`}
              type="button"
              onClick={() => onSelectType(doc.id)}
              className={`relative text-left p-3 rounded-lg border transition-all duration-200 flex flex-col justify-between group ${
                isSelected
                  ? 'bg-indigo-50/70 border-indigo-600 text-indigo-950 shadow-sm ring-1 ring-indigo-600/30 font-semibold'
                  : 'bg-white border-slate-200 text-slate-700 hover:border-slate-300 hover:bg-slate-50'
              }`}
            >
              {isSelected && (
                <div className="absolute top-2 right-2 w-4 h-4 rounded-full bg-indigo-600 text-white flex items-center justify-center">
                  <Check className="w-2.5 h-2.5 stroke-[3]" />
                </div>
              )}

              <div
                className={`w-8 h-8 rounded-md flex items-center justify-center mb-2 transition-colors ${
                  isSelected
                    ? 'bg-indigo-600 text-white'
                    : 'bg-slate-100 text-slate-600 group-hover:bg-slate-200/80'
                }`}
              >
                {ICON_MAP[doc.icon] || <FileText className="w-4 h-4" />}
              </div>

              <div>
                <p className="text-xs font-bold leading-snug line-clamp-1">{doc.name}</p>
                <p className="text-[10px] text-slate-500 mt-0.5 line-clamp-1">
                  {doc.fields.length > 0 ? `${doc.fields.length} Fields` : 'Auto Detect'}
                </p>
              </div>
            </button>
          );
        })}
      </div>
    </div>
  );
};
