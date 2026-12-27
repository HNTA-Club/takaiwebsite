import type * as Leaflet from "leaflet";
import gpxRoute from "./route.gpx?raw";
export async function initClubRoomMap() {
  const container = document.getElementById("map");
  if (!container) return;
  const leafletModule = await import("leaflet");
  const L = leafletModule.default;
  await import("leaflet-gpx");
  const map = L.map(container).setView([61.4978, 23.761], 15);
  L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
    attribution: "&copy; OpenStreetMap contributors",
    maxZoom: 19,
  }).addTo(map);
  if (typeof (L as any).GPX !== "function") {
    console.error("GPX plugin failed to register");
    return;
  }
  new (L as any).GPX(gpxRoute, {
    async: true,
    polyline_options: { color: "#2563eb", weight: 5, opacity: 0.9 },
    marker_options: { startIconUrl: "", endIconUrl: "", shadowUrl: "" },
  })
    .on("loaded", (e: Leaflet.LeafletEvent) => {
      map.fitBounds((e.target as Leaflet.FeatureGroup).getBounds());
    })
    .addTo(map);
  setTimeout(() => map.invalidateSize(), 100);
}
