import "../index.css"

import { StrictMode } from "react"
import { createRoot } from "react-dom/client"
import LineCategory from "@/components/charts/LineCategory"

createRoot(document.getElementById("root")!).render(
  <StrictMode>
    <LineCategory />
  </StrictMode>,
)
