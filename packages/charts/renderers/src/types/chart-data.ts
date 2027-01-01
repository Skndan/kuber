import { chartIcons, type ChartIconName } from "@/lib/chart-icons"

export type ChartValue = string | number

export type ChartDatum = Record<string, ChartValue>

export interface ChartSeries {
  key: string
  label: string
  color?: string
  icon?: ChartIconName
}

export interface TimeRangeOption {
  value: string
  label: string
  days: number
}

export interface BaseChartPayload {
  title?: string
  description?: string
  footerTitle?: string
  footerDescription?: string
  colors?: string[] | null
  /** Draws only the chart, on a transparent page. Header and footer are hidden. */
  bare?: boolean
}

export interface CartesianChartPayload extends BaseChartPayload {
  data: ChartDatum[]
  series: ChartSeries[]
  xKey: string
  xType?: "date" | "category"
  activeSeries?: string
  valueLabel?: string
  defaultTimeRange?: string
  referenceDate?: string
  timeRanges?: TimeRangeOption[]
}

export interface PieChartPayload extends BaseChartPayload {
  data: ChartDatum[]
  segments: ChartSeries[]
  nameKey: string
  valueKey: string
}

export interface RadialChartPayload extends BaseChartPayload {
  data: ChartDatum[]
  series: ChartSeries[]
  centerLabel?: string
}

export interface TooltipOptions {
  indicator?: "dot" | "line" | "dashed" | "none"
  hideLabel?: boolean
  valuePrefix?: string
  valueSuffix?: string
  showTotal?: boolean
  /** BCP 47 tag used to group digits; defaults to the device's. */
  locale?: string | null
  /** Point whose tooltip is open before the chart is touched. */
  defaultIndex?: number | null
}

export type CurveType = "natural" | "monotone" | "linear" | "step"

/** Options shared by the area, bar, line, and radar renderers. */
export interface CategoryChartPayload extends BaseChartPayload {
  /** A datum may carry `fill` to override the series color for that point. */
  data: ChartDatum[]
  series: ChartSeries[]
  xKey: string
  /** Shortens axis labels to this many characters. */
  tickLength?: number | null
  showGrid?: boolean
  showLegend?: boolean
  tooltip?: TooltipOptions | null
  /** When false, changes appear at once. */
  animate?: boolean
}

/** A dot at a fixed position, drawn once the area has finished moving. */
export interface ChartMarker {
  category: string
  value: number
  color: string
  borderColor?: string | null
}

export interface AreaCategoryPayload extends CategoryChartPayload {
  showXAxis?: boolean
  strokeWidth?: number
  /** Top of the value axis; fits the data when missing. */
  maxValue?: number | null
  markers?: ChartMarker[]
  curve?: CurveType
  stack?: "none" | "stacked" | "expanded"
  gradient?: boolean
  showYAxis?: boolean
}

export interface BarCategoryPayload extends CategoryChartPayload {
  horizontal?: boolean
  stacked?: boolean
  labels?: "none" | "outside" | "inside"
  activeIndex?: number | null
  negativeColor?: string | null
}

export interface LineCategoryPayload extends CategoryChartPayload {
  curve?: CurveType
  dots?: "none" | "filled" | "commit"
  labels?: "none" | "value" | "category"
  showYAxis?: boolean
}

export interface RadarCardPayload extends CategoryChartPayload {
  grid?: "polygon" | "circle" | "none"
  radialLines?: boolean
  gridFill?: boolean
  filled?: boolean
  dots?: boolean
  showRadiusAxis?: boolean
  showValues?: boolean
}

export interface PieCardPayload extends PieChartPayload {
  innerData?: ChartDatum[] | null
  donut?: boolean
  separators?: boolean
  labels?: "none" | "outside" | "inside"
  labelLines?: boolean
  showLegend?: boolean
  centerLabel?: string | null
  activeKey?: string | null
  /** Lets a tap on a slice make it the active one. */
  selectable?: boolean
  tooltip?: TooltipOptions | null
}

export interface RadialCardPayload extends PieChartPayload {
  startAngle?: number
  endAngle?: number
  maxValue?: number | null
  showTrack?: boolean
  showGrid?: boolean
  showLabels?: boolean
  showLegend?: boolean
  centerLabel?: string | null
  tooltip?: TooltipOptions | null
}

/** Shown only when a renderer is opened without a Flutter payload. */
export const demoCategoryPayload: CategoryChartPayload = {
  description: "January - June",
  xKey: "category",
  tickLength: 3,
  series: [
    { key: "desktop", label: "Desktop" },
    { key: "mobile", label: "Mobile" },
  ],
  data: [
    { category: "January", desktop: 186, mobile: 80 },
    { category: "February", desktop: 305, mobile: 200 },
    { category: "March", desktop: 237, mobile: 120 },
    { category: "April", desktop: 73, mobile: 190 },
    { category: "May", desktop: 209, mobile: 130 },
    { category: "June", desktop: 214, mobile: 140 },
  ],
}

/** Shown only when a renderer is opened without a Flutter payload. */
export const demoSegmentPayload: PieChartPayload = {
  description: "January - June",
  nameKey: "name",
  valueKey: "value",
  segments: [
    { key: "chrome", label: "Chrome" },
    { key: "safari", label: "Safari" },
    { key: "firefox", label: "Firefox" },
  ],
  data: [
    { name: "chrome", value: 275 },
    { name: "safari", value: 200 },
    { name: "firefox", value: 187 },
  ],
}

/** Short form for tight spaces, such as 45K. */
export function compactNumber(value: unknown, decimals = 1) {
  return Number(value).toLocaleString(undefined, {
    notation: "compact",
    maximumFractionDigits: decimals,
  })
}

export function categoryTick(length?: number | null) {
  return (value: unknown) => (length ? String(value).slice(0, length) : String(value))
}

export function chartConfigFromSeries(series: ChartSeries[], colors?: string[] | null) {
  return Object.fromEntries(
    series.map((item, index) => [
      item.key,
      {
        label: item.label,
        icon: item.icon ? chartIcons[item.icon] : undefined,
        color:
          item.color ??
          colors?.[index] ??
          `var(--chart-${(index % 5) + 1})`,
      },
    ]),
  )
}

export function chartConfigWithValue(
  valueKey: string,
  valueLabel: string,
  series: ChartSeries[],
  colors?: string[] | null,
) {
  return {
    [valueKey]: { label: valueLabel },
    ...chartConfigFromSeries(series, colors),
  }
}
