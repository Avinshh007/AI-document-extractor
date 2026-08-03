import React from 'react';
import { History, X, Clock, FileText, ChevronRight, Trash2, ArrowRight } from 'lucide-react';
import { RecentExtractionItem } from '../types';

interface RecentExtractionsModalProps {
  isOpen: boolean;
  onClose: () => void;
  items: RecentExtractionItem[];
  onSelectRecent: (item: RecentExtractionItem) => void;
  onClearHistory: () => void;
}

export const RecentExtractionsModal: React.FC<RecentExtractionsModalProps> = ({
  isOpen,
  onClose,
  items,
  onSelectRecent,
  onClearHistory,
}) => {
  if (!isOpen) return null;

  return (
    <div className="fixed inset-0 z-50 overflow-hidden bg-slate-900/60 backdrop-blur-xs flex justify-end animate-fadeIn">
      <div className="w-full max-w-md bg-white h-full shadow-2xl flex flex-col border-l border-slate-200 animate-slideLeft">
        {/* Header */}
        <div className="p-5 border-b border-slate-200 flex items-center justify-between bg-slate-50">
          <div className="flex items-center gap-2.5">
            <div className="w-9 h-9 rounded-lg bg-indigo-100 text-indigo-700 flex items-center justify-center font-bold">
              <History className="w-5 h-5" />
            </div>
            <div>
              <h2 className="text-base font-bold text-slate-900 flex items-center gap-2">
                Recent Extractions
                <span className="text-xs px-2 py-0.5 rounded-full bg-indigo-50 text-indigo-700 border border-indigo-200 font-semibold">
                  Last 5
                </span>
              </h2>
              <p className="text-xs text-slate-500">History stored in local cache</p>
            </div>
          </div>

          <button
            type="button"
            onClick={onClose}
            className="p-2 text-slate-400 hover:text-slate-700 hover:bg-slate-200/60 rounded-lg transition-colors"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        {/* Content list */}
        <div className="flex-1 overflow-y-auto p-4 space-y-3">
          {items.length === 0 ? (
            <div className="py-16 text-center text-slate-400 space-y-3">
              <div className="w-12 h-12 rounded-full bg-slate-100 text-slate-400 flex items-center justify-center mx-auto">
                <FileText className="w-6 h-6" />
              </div>
              <div>
                <p className="text-sm font-semibold text-slate-700">No Recent Extractions</p>
                <p className="text-xs text-slate-500 max-w-xs mx-auto mt-1">
                  Upload a marks memo or document and run extraction to see your recent items here.
                </p>
              </div>
            </div>
          ) : (
            items.map((item) => {
              const studentName =
                item.extractionResult.data.studentName ||
                item.extractionResult.data.name ||
                item.fileName;
              const dateStr = new Date(item.timestamp).toLocaleTimeString([], {
                hour: '2-digit',
                minute: '2-digit',
                month: 'short',
                day: 'numeric',
              });

              return (
                <div
                  key={item.id}
                  onClick={() => {
                    onSelectRecent(item);
                    onClose();
                  }}
                  className="group bg-white rounded-xl border border-slate-200 p-3.5 hover:border-indigo-500 hover:shadow-md transition-all cursor-pointer flex items-center gap-3"
                >
                  {/* Image Thumbnail */}
                  <div className="w-14 h-16 rounded-lg bg-slate-900 overflow-hidden shrink-0 border border-slate-200 relative">
                    <img
                      src={item.imageBase64}
                      alt={item.fileName}
                      className="w-full h-full object-cover group-hover:scale-105 transition-transform"
                    />
                  </div>

                  {/* Details */}
                  <div className="flex-1 min-w-0">
                    <div className="flex items-center justify-between gap-1 mb-1">
                      <span className="text-xs font-bold text-indigo-600 truncate uppercase tracking-wider">
                        {item.detectedType || item.documentType}
                      </span>
                      <span className="text-[10px] text-slate-400 font-medium flex items-center gap-1 shrink-0">
                        <Clock className="w-3 h-3" />
                        {dateStr}
                      </span>
                    </div>

                    <h4 className="text-sm font-bold text-slate-800 truncate group-hover:text-indigo-600 transition-colors">
                      {String(studentName)}
                    </h4>

                    <p className="text-xs text-slate-500 truncate mt-0.5 font-mono">
                      {item.fileName}
                    </p>
                  </div>

                  <div className="text-slate-300 group-hover:text-indigo-600 transition-colors">
                    <ChevronRight className="w-5 h-5" />
                  </div>
                </div>
              );
            })
          )}
        </div>

        {/* Footer */}
        {items.length > 0 && (
          <div className="p-4 border-t border-slate-200 bg-slate-50 flex items-center justify-between">
            <button
              type="button"
              onClick={onClearHistory}
              className="inline-flex items-center gap-1.5 text-xs font-bold text-red-600 hover:text-red-700 hover:bg-red-50 px-3 py-2 rounded-lg border border-red-200/60 transition-colors"
            >
              <Trash2 className="w-3.5 h-3.5" />
              <span>Clear History</span>
            </button>

            <button
              type="button"
              onClick={onClose}
              className="inline-flex items-center gap-1.5 text-xs font-bold text-slate-700 bg-white hover:bg-slate-100 px-4 py-2 rounded-lg border border-slate-200 transition-colors shadow-xs"
            >
              <span>Close</span>
            </button>
          </div>
        )}
      </div>
    </div>
  );
};
