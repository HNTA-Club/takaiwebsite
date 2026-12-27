import L from "leaflet";
import "leaflet/dist/leaflet.css";
import "leaflet-gpx";
import gpxRoute from "./route.gpx?raw";

export function initClubRoomMap() {
  const container = document.getElementById("map");
  if (!container) return;
  const map = L.map(container);
  L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
    attribution: "&copy; OpenStreetMap contributors",
  }).addTo(map);
  new L.GPX(gpxRoute, {
    async: true,
    polyline_options: { color: "#2563eb", weight: 5, opacity: 0.9 },
    marker_options: { startIconUrl: "", endIconUrl: "", shadowUrl: "" },
  })
    .on("loaded", (e: L.LeafletEvent) => {
      map.fitBounds((e.target as L.FeatureGroup).getBounds());
    })
    .addTo(map);
}
