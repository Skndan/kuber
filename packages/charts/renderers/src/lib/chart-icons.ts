import {
  ArrowDownFromLine,
  ArrowUpFromLine,
  Footprints,
  TrendingDown,
  TrendingUp,
  Waves,
} from "lucide-react"

/** Icons a series can use in legends and tooltips. Keep in sync with Dart `ChartIcon`. */
export const chartIcons = {
  trendingUp: TrendingUp,
  trendingDown: TrendingDown,
  arrowUp: ArrowUpFromLine,
  arrowDown: ArrowDownFromLine,
  footprints: Footprints,
  waves: Waves,
}

export type ChartIconName = keyof typeof chartIcons
