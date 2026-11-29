import { categoryGradient } from "@/lib/format";

// Local illustrative fallbacks for the four academic demo covers.
const demoCovers: Record<string, string> = {
  "/wp-content/uploads/2026/11/ohd-tv-1280x720-en-aikorkem-bekeyeva-768x432.png": "data:image/svg+xml,%3Csvg%20xmlns%3D%22http%3A%2F%2Fwww.w3.org%2F2000%2Fsvg%22%20width%3D%22800%22%20height%3D%22360%22%20viewBox%3D%220%200%20800%20360%22%3E%3Cdefs%3E%3ClinearGradient%20id%3D%22g%22%3E%3Cstop%20stop-color%3D%22%23075985%22%2F%3E%3Cstop%20offset%3D%221%22%20stop-color%3D%22%230891b2%22%2F%3E%3C%2FlinearGradient%3E%3C%2Fdefs%3E%3Crect%20width%3D%22800%22%20height%3D%22360%22%20fill%3D%22url(%23g)%22%2F%3E%3Ccircle%20cx%3D%22650%22%20cy%3D%22180%22%20r%3D%22153%22%20fill%3D%22white%22%20opacity%3D%22.07%22%2F%3E%3Cg%20opacity%3D%22.55%22%3E%3Cpath%20d%3D%22M570%2078h48v66h66v48h-66v66h-48v-66h-66v-48h66z%22%20fill%3D%22none%22%20stroke%3D%22white%22%20stroke-width%3D%225%22%2F%3E%3C%2Fg%3E%3Cg%20fill%3D%22white%22%20font-family%3D%22Arial%2Csans-serif%22%3E%3Ctext%20x%3D%2242%22%20y%3D%22105%22%20font-size%3D%2218%22%20letter-spacing%3D%223%22%3EMEDICINE%3C%2Ftext%3E%3Ctext%20x%3D%2242%22%20y%3D%22178%22%20font-size%3D%2239%22%20font-weight%3D%22700%22%3EOpen%20House%3C%2Ftext%3E%3Ctext%20x%3D%2244%22%20y%3D%22224%22%20font-size%3D%2220%22%3E28%20NOV%202026%3C%2Ftext%3E%3Ctext%20x%3D%2244%22%20y%3D%22310%22%20font-size%3D%2213%22%20opacity%3D%22.8%22%3EBILETFLOW%20%E2%80%A2%20DEMO%20EVENT%3C%2Ftext%3E%3C%2Fg%3E%3C%2Fsvg%3E",
  "/wp-content/uploads/2026/11/1-1-768x432.png": "data:image/svg+xml,%3Csvg%20xmlns%3D%22http%3A%2F%2Fwww.w3.org%2F2000%2Fsvg%22%20width%3D%22800%22%20height%3D%22360%22%20viewBox%3D%220%200%20800%20360%22%3E%3Cdefs%3E%3ClinearGradient%20id%3D%22g%22%3E%3Cstop%20stop-color%3D%22%23312e81%22%2F%3E%3Cstop%20offset%3D%221%22%20stop-color%3D%22%236366f1%22%2F%3E%3C%2FlinearGradient%3E%3C%2Fdefs%3E%3Crect%20width%3D%22800%22%20height%3D%22360%22%20fill%3D%22url(%23g)%22%2F%3E%3Ccircle%20cx%3D%22650%22%20cy%3D%22180%22%20r%3D%22153%22%20fill%3D%22white%22%20opacity%3D%22.07%22%2F%3E%3Cg%20opacity%3D%22.55%22%3E%3Cpath%20d%3D%22M512%20104q54-24%20102%208v144q-48-32-102-8zm102%208q48-32%20102-8v144q-54-24-102%208z%22%20fill%3D%22none%22%20stroke%3D%22white%22%20stroke-width%3D%225%22%2F%3E%3C%2Fg%3E%3Cg%20fill%3D%22white%22%20font-family%3D%22Arial%2Csans-serif%22%3E%3Ctext%20x%3D%2242%22%20y%3D%22105%22%20font-size%3D%2218%22%20letter-spacing%3D%223%22%3EEDUCATION%3C%2Ftext%3E%3Ctext%20x%3D%2242%22%20y%3D%22178%22%20font-size%3D%2239%22%20font-weight%3D%22700%22%3EAcademic%20Libraries%3C%2Ftext%3E%3Ctext%20x%3D%2244%22%20y%3D%22224%22%20font-size%3D%2220%22%3E30%20NOV%20%E2%80%93%204%20DEC%202026%3C%2Ftext%3E%3Ctext%20x%3D%2244%22%20y%3D%22310%22%20font-size%3D%2213%22%20opacity%3D%22.8%22%3EBILETFLOW%20%E2%80%A2%20DEMO%20EVENT%3C%2Ftext%3E%3C%2Fg%3E%3C%2Fsvg%3E",
  "/wp-content/uploads/2026/11/nugsb-impact-central-the-abcd-way-1280-x-720-piks.-1-768x432.png": "data:image/svg+xml,%3Csvg%20xmlns%3D%22http%3A%2F%2Fwww.w3.org%2F2000%2Fsvg%22%20width%3D%22800%22%20height%3D%22360%22%20viewBox%3D%220%200%20800%20360%22%3E%3Cdefs%3E%3ClinearGradient%20id%3D%22g%22%3E%3Cstop%20stop-color%3D%22%23134e4a%22%2F%3E%3Cstop%20offset%3D%221%22%20stop-color%3D%22%230d9488%22%2F%3E%3C%2FlinearGradient%3E%3C%2Fdefs%3E%3Crect%20width%3D%22800%22%20height%3D%22360%22%20fill%3D%22url(%23g)%22%2F%3E%3Ccircle%20cx%3D%22650%22%20cy%3D%22180%22%20r%3D%22153%22%20fill%3D%22white%22%20opacity%3D%22.07%22%2F%3E%3Cg%20opacity%3D%22.55%22%3E%3Cpath%20d%3D%22M510%20252V192h44v60m18%200V150h44v102m18%200V100h44v152M510%20160l70-46%2050%2010%2060-56%22%20fill%3D%22none%22%20stroke%3D%22white%22%20stroke-width%3D%225%22%2F%3E%3C%2Fg%3E%3Cg%20fill%3D%22white%22%20font-family%3D%22Arial%2Csans-serif%22%3E%3Ctext%20x%3D%2242%22%20y%3D%22105%22%20font-size%3D%2218%22%20letter-spacing%3D%223%22%3EBUSINESS%3C%2Ftext%3E%3Ctext%20x%3D%2242%22%20y%3D%22178%22%20font-size%3D%2239%22%20font-weight%3D%22700%22%3EImpact%20Central%202026%3C%2Ftext%3E%3Ctext%20x%3D%2244%22%20y%3D%22224%22%20font-size%3D%2220%22%3E4%E2%80%935%20DEC%202026%3C%2Ftext%3E%3Ctext%20x%3D%2244%22%20y%3D%22310%22%20font-size%3D%2213%22%20opacity%3D%22.8%22%3EBILETFLOW%20%E2%80%A2%20DEMO%20EVENT%3C%2Ftext%3E%3C%2Fg%3E%3C%2Fsvg%3E",
  "/wp-content/uploads/2026/11/5427072142555161689-assel-ultanbay-768x432.jpg": "data:image/svg+xml,%3Csvg%20xmlns%3D%22http%3A%2F%2Fwww.w3.org%2F2000%2Fsvg%22%20width%3D%22800%22%20height%3D%22360%22%20viewBox%3D%220%200%20800%20360%22%3E%3Cdefs%3E%3ClinearGradient%20id%3D%22g%22%3E%3Cstop%20stop-color%3D%22%23581c87%22%2F%3E%3Cstop%20offset%3D%221%22%20stop-color%3D%22%239333ea%22%2F%3E%3C%2FlinearGradient%3E%3C%2Fdefs%3E%3Crect%20width%3D%22800%22%20height%3D%22360%22%20fill%3D%22url(%23g)%22%2F%3E%3Ccircle%20cx%3D%22650%22%20cy%3D%22180%22%20r%3D%22153%22%20fill%3D%22white%22%20opacity%3D%22.07%22%2F%3E%3Cg%20opacity%3D%22.55%22%3E%3Cpath%20d%3D%22M548%20105l-50%2065%2050%2065m112-130%2050%2065-50%2065m-25-148-64%20166%22%20fill%3D%22none%22%20stroke%3D%22white%22%20stroke-width%3D%226%22%2F%3E%3C%2Fg%3E%3Cg%20fill%3D%22white%22%20font-family%3D%22Arial%2Csans-serif%22%3E%3Ctext%20x%3D%2242%22%20y%3D%22105%22%20font-size%3D%2218%22%20letter-spacing%3D%223%22%3ETECHNOLOGY%3C%2Ftext%3E%3Ctext%20x%3D%2242%22%20y%3D%22178%22%20font-size%3D%2239%22%20font-weight%3D%22700%22%3EMarkethon%208.0%3C%2Ftext%3E%3Ctext%20x%3D%2244%22%20y%3D%22224%22%20font-size%3D%2220%22%3E5%20DEC%202026%3C%2Ftext%3E%3Ctext%20x%3D%2244%22%20y%3D%22310%22%20font-size%3D%2213%22%20opacity%3D%22.8%22%3EBILETFLOW%20%E2%80%A2%20DEMO%20EVENT%3C%2Ftext%3E%3C%2Fg%3E%3C%2Fsvg%3E"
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
        backgroundImage = `url(${JSON.stringify(url.href)})${fallback ? `, url(${JSON.stringify(fallback)})` : ""}`;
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
