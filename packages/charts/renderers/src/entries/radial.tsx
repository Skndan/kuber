import "../index.css"

import { StrictMode } from "react"
import { createRoot } from "react-dom/client"
import RadialCard from "@/components/charts/RadialCard"

createRoot(document.getElementById("root")!).render(
  <StrictMode>
    <RadialCard />
  </StrictMode>,
)
