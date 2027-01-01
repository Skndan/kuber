import { Area, AreaChart, CartesianGrid, ReferenceDot, XAxis, YAxis } from "recharts"

import { ChartCard } from "@/components/chart-card"
import { ChartConfig, ChartLegend, ChartLegendContent } from "@/components/ui/chart"
import { chartTooltip } from "@/lib/chart-parts"
import { useFlutterChart } from "@/lib/flutter-bridge"
import { cn } from "@/lib/utils"
import {
  AreaCategoryPayload,
  categoryTick,
  chartConfigFromSeries,
  compactNumber,
  demoCategoryPayload,
} from "@/types/chart-data"

const defaultPayload: AreaCategoryPayload = {
  ...demoCategoryPayload,
  title: "Area Chart",
  curve: "natural",
  stack: "stacked",
}

export default function AreaCategory() {
  const payload = useFlutterChart(defaultPayload)
  const config = chartConfigFromSeries(payload.series, payload.colors) as ChartConfig
  const expanded = payload.stack === "expanded"
  const stacked = expanded || payload.stack === "stacked"
  const animate = payload.animate !== false
  const yDomain: [number, number | "auto"] = [0, payload.maxValue ?? "auto"]

  return (
    <ChartCard payload={payload} config={config}>
      <AreaChart
        accessibilityLayer
        data={payload.data}
        margin={{
          top: 12,
          left: payload.showYAxis ? 0 : 12,
          right: 12,
          bottom: payload.showXAxis === false ? 12 : 0,
        }}
        stackOffset={expanded ? "expand" : "none"}
      >
        <defs>
          {payload.series.map((series) => (
            <linearGradient key={series.key} id={`fill-${series.key}`} x1="0" y1="0" x2="0" y2="1">
              <stop offset="5%" stopColor={`var(--color-${series.key})`} stopOpacity={0.8} />
              <stop offset="95%" stopColor={`var(--color-${series.key})`} stopOpacity={0.1} />
            </linearGradient>
          ))}
        </defs>
        {payload.showGrid === false ? null : <CartesianGrid vertical={false} />}
        <XAxis
          dataKey={payload.xKey}
          tickLine={false}
          axisLine={false}
          tickMargin={8}
          tickFormatter={categoryTick(payload.tickLength)}
          hide={payload.showXAxis === false}
        />
        {payload.showYAxis ? (
          <YAxis
            tickLine={false}
            axisLine={false}
            tickMargin={8}
            tickCount={4}
            width={44}
            domain={yDomain}
            tickFormatter={(value) => compactNumber(value)}
          />
        ) : (
          <YAxis hide domain={yDomain} />
        )}
        {chartTooltip(config, payload.tooltip, {
          totalKeys: payload.series.map((series) => series.key),
        })}
        {payload.series.map((series) => (
          <Area
            key={series.key}
            dataKey={series.key}
            type={payload.curve ?? "natural"}
            fill={payload.gradient ? `url(#fill-${series.key})` : `var(--color-${series.key})`}
            fillOpacity={0.4}
            stroke={`var(--color-${series.key})`}
            strokeWidth={payload.strokeWidth ?? 1}
            isAnimationActive={animate}
            stackId={stacked ? "a" : undefined}
          />
        ))}
        {(payload.markers ?? []).map((marker) => (
          <ReferenceDot
            key={`${marker.category}-${marker.value}`}
            x={marker.category}
            y={marker.value}
            r={7}
            fill={marker.color}
            stroke={marker.borderColor ?? marker.color}
            strokeWidth={3}
            isFront
            className={cn(
              animate &&
                "origin-center animate-in fade-in zoom-in-50 fill-mode-both delay-1000 duration-300 [transform-box:fill-box]",
            )}
          />
        ))}
        {payload.showLegend ? <ChartLegend content={<ChartLegendContent />} /> : null}
      </AreaChart>
    </ChartCard>
  )
}
