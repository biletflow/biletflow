import { categoryGradient } from "@/lib/format";

// Local illustrative fallbacks for the four academic demo covers.
const demoCovers: Record<string, string> = {
  "/wp-content/uploads/2026/11/ohd-tv-1280x720-en-aikorkem-bekeyeva-768x432.png": "/events/nusom-open-house.webp",
  "/wp-content/uploads/2026/11/1-1-768x432.png": "/events/ealtraining-2026.webp",
  "/wp-content/uploads/2026/11/nugsb-impact-central-the-abcd-way-1280-x-720-piks.-1-768x432.png": "/events/impact-central-2026.webp",
  "/wp-content/uploads/2026/11/5427072142555161689-assel-ultanbay-768x432.jpg": "/events/markethon-8-0.webp"
};

export function EventCover({
  category,
  image,
}: {
  category: string | null;
  image: string | null;
}) {
  let backgroundImage: string | undefined;
  if (image) {
    try {
      const url = new URL(image);
      if (url.protocol === "https:" && !url.username && !url.password) {
        const fallback = url.hostname === "nu.edu.kz" ? demoCovers[url.pathname] : undefined;
        backgroundImage = fallback ? `url(${JSON.stringify(fallback)}), url(${JSON.stringify(url.href)})` : `url(${JSON.stringify(url.href)})`;
      }
    } catch {
      // Older image references may be invalid. Keep the category gradient.
    }
  }
  return (
    <div
      aria-hidden
      className={`absolute inset-0 bg-cover bg-center bg-gradient-to-br ${categoryGradient(category)}`}
    >
      {backgroundImage ? (
        <div
          className="absolute inset-0 bg-cover bg-center"
          style={{ backgroundImage }}
        />
      ) : null}
    </div>
  );
}
