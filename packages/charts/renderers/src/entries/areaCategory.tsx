import "../index.css"

import { StrictMode } from "react"
import { createRoot } from "react-dom/client"
import AreaCategory from "@/components/charts/AreaCategory"

createRoot(document.getElementById("root")!).render(
  <StrictMode>
    <AreaCategory />
  </StrictMode>,
)
