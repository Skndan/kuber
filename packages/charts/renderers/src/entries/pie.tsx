import "../index.css"

import { StrictMode } from "react"
import { createRoot } from "react-dom/client"
import PieCard from "@/components/charts/PieCard"

createRoot(document.getElementById("root")!).render(
  <StrictMode>
    <PieCard />
  </StrictMode>,
)
