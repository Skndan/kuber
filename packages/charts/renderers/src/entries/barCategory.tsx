import "../index.css"

import { StrictMode } from "react"
import { createRoot } from "react-dom/client"
import BarCategory from "@/components/charts/BarCategory"

createRoot(document.getElementById("root")!).render(
  <StrictMode>
    <BarCategory />
  </StrictMode>,
)
