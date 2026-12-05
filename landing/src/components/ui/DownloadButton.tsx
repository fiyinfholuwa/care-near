"use client";

import type { ReactNode } from "react";
import { useDownload } from "./DownloadProvider";

interface DownloadButtonProps {
  children: ReactNode;
  className?: string;
}

export function DownloadButton({ children, className }: DownloadButtonProps) {
  const { open } = useDownload();
  return (
    <button type="button" onClick={open} className={className} aria-haspopup="dialog">
      {children}
    </button>
  );
}
