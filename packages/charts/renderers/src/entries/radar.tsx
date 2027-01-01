import "../index.css"

import { StrictMode } from "react"
import { createRoot } from "react-dom/client"
import RadarCard from "@/components/charts/RadarCard"

createRoot(document.getElementById("root")!).render(
  <StrictMode>
    <RadarCard />
  </StrictMode>,
)
