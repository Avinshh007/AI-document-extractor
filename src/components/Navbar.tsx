import React from 'react';
import { Cpu, Sparkles, History } from 'lucide-react';

interface NavbarProps {
  recentCount?: number;
  onOpenRecent?: () => void;
}

export const Navbar: React.FC<NavbarProps> = ({ recentCount = 0, onOpenRecent }) => {
  return (
    <header id="app-navbar" className="h-16 flex items-center justify-between px-4 sm:px-8 bg-white border-b border-slate-200 shadow-xs sticky top-0 z-30">
      <div className="flex items-center gap-3">
        <div className="w-8 h-8 bg-indigo-600 rounded flex items-center justify-center text-white font-bold text-base shadow-sm">
          D
        </div>
        <h1 className="text-lg sm:text-xl font-bold tracking-tight text-slate-900 flex items-center gap-2">
          DocExtract <span className="text-indigo-600">AI</span>
        </h1>
      </div>

      <div className="flex items-center gap-3 sm:gap-4">
        {onOpenRecent && (
          <button
            type="button"
            onClick={onOpenRecent}
            className="inline-flex items-center gap-2 px-3 py-1.5 rounded-lg bg-white hover:bg-slate-50 text-slate-700 text-xs font-bold border border-slate-200 transition-colors shadow-xs"
          >
            <History className="w-4 h-4 text-indigo-600" />
            <span className="hidden sm:inline">Recent Extractions</span>
            <span className="inline-flex items-center justify-center w-5 h-5 text-[11px] font-bold rounded-full bg-indigo-600 text-white">
              {recentCount}
            </span>
          </button>
        )}

        <div className="hidden md:flex items-center gap-2 px-3 py-1.5 rounded-md bg-slate-100 text-slate-700 text-xs font-semibold border border-slate-200">
          <Cpu className="w-3.5 h-3.5 text-indigo-600" />
          <span>Gemini 3.6 Flash</span>
        </div>

        <div className="flex items-center gap-2">
          <span className="inline-flex items-center gap-1.5 text-xs font-bold px-2.5 py-1 rounded-full bg-indigo-50 text-indigo-700 border border-indigo-200">
            <Sparkles className="w-3.5 h-3.5 text-indigo-600" />
            Structured Parser
          </span>
        </div>
      </div>
    </header>
  );
};

