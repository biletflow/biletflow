import { defineRouting } from "next-intl/routing";

export const routing = defineRouting({
  // Start in English for the public academic demo; all three locales remain available.
  locales: ["ru", "kk", "en"],
  defaultLocale: "en",
  localeDetection: false,
});

export type Locale = (typeof routing.locales)[number];

export const localeLabels: Record<Locale, string> = {
  ru: "РУ",
  kk: "ҚҚ",
  en: "EN",
};
