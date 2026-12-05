import { ImageResponse } from "next/og";

export const size = { width: 180, height: 180 };
export const contentType = "image/png";

export default function AppleIcon() {
  return new ImageResponse(
    (
      <div
        style={{
          width: "100%",
          height: "100%",
          display: "flex",
          alignItems: "center",
          justifyContent: "center",
          background: "linear-gradient(135deg, #115E59 0%, #0F766E 55%, #14B8A6 100%)",
        }}
      >
        <svg width="132" height="132" viewBox="0 0 64 64">
          <path d="M32 10c-8.8 0-16 6.9-16 15.5C16 36.8 32 54 32 54s16-17.2 16-28.5C48 16.9 40.8 10 32 10z" fill="#fff" />
          <path d="M29 18h6v6h6v6h-6v6h-6v-6h-6v-6h6z" fill="#0F766E" />
        </svg>
      </div>
    ),
    { ...size },
  );
}
