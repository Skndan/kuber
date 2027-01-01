import { PolarAngleAxis, PolarGrid, PolarRadiusAxis, Radar, RadarChart } from "recharts"

import { ChartCard } from "@/components/chart-card"
import { ChartConfig, ChartLegend, ChartLegendContent } from "@/components/ui/chart"
import { chartTooltip } from "@/lib/chart-parts"
import { useFlutterChart } from "@/lib/flutter-bridge"
import {
  categoryTick,
  chartConfigFromSeries,
  compactNumber,
  demoCategoryPayload,
  RadarCardPayload,
} from "@/types/chart-data"

const defaultPayload: RadarCardPayload = {
  ...demoCategoryPayload,
  title: "Radar Chart",
}

interface TickProps {
  x?: number
  y?: number
  textAnchor?: string
  index?: number
}

export default function RadarCard() {
  const payload = useFlutterChart(defaultPayload)
  const firstKey = payload.series[0]?.key
  const config = {
    ...chartConfigFromSeries(payload.series, payload.colors),
    "grid-fill": { color: `var(--color-${firstKey})` },
  } as ChartConfig
  const grid = payload.grid ?? "polygon"
  const filled = payload.filled !== false
  const tick = categoryTick(payload.tickLength)

  const valueTick = ({ x = 0, y = 0, textAnchor, index = 0 }: TickProps) => {
    const row = payload.data[index]
    if (!row) return <g />
    return (
      <text x={x} y={y} textAnchor={textAnchor as "middle"} fontSize={12}>
        <tspan x={x} className="fill-foreground font-medium">
          {payload.series.map((series) => compactNumber(row[series.key], 0)).join(" / ")}
        </tspan>
        <tspan x={x} dy="1.1em" className="fill-muted-foreground">
          {tick(row[payload.xKey])}
        </tspan>
      </text>
    )
  }

  return (
    <ChartCard payload={payload} config={config} centered>
      <RadarChart
        data={payload.data}
        outerRadius={payload.showValues ? "62%" : "78%"}
        margin={{ top: 8, bottom: 8 }}
      >
        {chartTooltip(config, payload.tooltip, {
          totalKeys: payload.series.map((series) => series.key),
        })}
        {grid === "none" ? null : (
          <PolarGrid
            gridType={grid}
            radialLines={payload.radialLines !== false}
            className={payload.gridFill ? "fill-(--color-grid-fill) opacity-20" : undefined}
          />
        )}
        <PolarAngleAxis
          dataKey={payload.xKey}
          tick={payload.showValues ? valueTick : undefined}
          tickFormatter={tick}
        />
        {payload.showRadiusAxis ? (
          <PolarRadiusAxis
            angle={60}
            axisLine={false}
            stroke="var(--muted-foreground)"
            tickFormatter={(value) => compactNumber(value)}
          />
        ) : null}
        {payload.series.map((series, index) => (
          <Radar
            key={series.key}
            dataKey={series.key}
            fill={`var(--color-${series.key})`}
            fillOpacity={filled ? (index === 0 ? 0.6 : 0.4) : 0}
            stroke={`var(--color-${series.key})`}
            strokeWidth={filled ? 1 : 2}
            isAnimationActive={payload.animate !== false}
            dot={payload.dots ? { r: 4, fillOpacity: 1 } : false}
          />
        ))}
        {payload.showLegend ? <ChartLegend content={<ChartLegendContent />} /> : null}
      </RadarChart>
    </ChartCard>
  )
}
