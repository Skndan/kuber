import { GitCommitVertical } from "lucide-react"
import { CartesianGrid, LabelList, Line, LineChart, XAxis, YAxis } from "recharts"

import { ChartCard } from "@/components/chart-card"
import { ChartConfig, ChartLegend, ChartLegendContent } from "@/components/ui/chart"
import { chartTooltip } from "@/lib/chart-parts"
import { useFlutterChart } from "@/lib/flutter-bridge"
import {
  categoryTick,
  chartConfigFromSeries,
  ChartDatum,
  compactNumber,
  demoCategoryPayload,
  LineCategoryPayload,
} from "@/types/chart-data"

const defaultPayload: LineCategoryPayload = {
  ...demoCategoryPayload,
  title: "Line Chart",
  curve: "natural",
}

const iconSize = 24

interface DotProps {
  key?: string
  cx?: number
  cy?: number
  payload?: ChartDatum
}

function dotRenderer(style: LineCategoryPayload["dots"], color: string) {
  if (!style || style === "none") return false
  return function renderDot({ key, cx, cy, payload }: DotProps) {
    if (cx === undefined || cy === undefined) return <g key={key} />
    const fill = String(payload?.fill ?? color)
    if (style === "commit") {
      return (
        <GitCommitVertical
          key={key}
          x={cx - iconSize / 2}
          y={cy - iconSize / 2}
          width={iconSize}
          height={iconSize}
          fill="var(--card)"
          stroke={fill}
        />
      )
    }
    return <circle key={key} cx={cx} cy={cy} r={4} fill={fill} />
  }
}

export default function LineCategory() {
  const payload = useFlutterChart(defaultPayload)
  const config = chartConfigFromSeries(payload.series, payload.colors) as ChartConfig
  const labels = payload.labels ?? "none"
  const tick = categoryTick(payload.tickLength)

  return (
    <ChartCard payload={payload} config={config}>
      <LineChart
        accessibilityLayer
        data={payload.data}
        margin={{
          top: labels === "none" ? 12 : 28,
          left: payload.showYAxis ? 0 : 20,
          right: 20,
        }}
      >
        {payload.showGrid === false ? null : <CartesianGrid vertical={false} />}
        <XAxis
          dataKey={payload.xKey}
          tickLine={false}
          axisLine={false}
          tickMargin={8}
          tickFormatter={tick}
          hide={labels === "category"}
        />
        {payload.showYAxis ? (
          <YAxis
            tickLine={false}
            axisLine={false}
            tickMargin={8}
            tickCount={4}
            width={44}
            tickFormatter={(value) => compactNumber(value)}
          />
        ) : null}
        {chartTooltip(config, payload.tooltip, {
          totalKeys: payload.series.map((series) => series.key),
        })}
        {payload.series.map((series) => (
          <Line
            key={series.key}
            dataKey={series.key}
            type={payload.curve ?? "natural"}
            stroke={`var(--color-${series.key})`}
            strokeWidth={2}
            isAnimationActive={payload.animate !== false}
            dot={dotRenderer(payload.dots, `var(--color-${series.key})`)}
            activeDot={{ r: 6 }}
          >
            {labels === "none" ? null : (
              <LabelList
                dataKey={labels === "category" ? payload.xKey : series.key}
                position="top"
                offset={12}
                className="fill-foreground"
                fontSize={12}
                formatter={
                  labels === "category"
                    ? tick
                    : (value: unknown) => Number(value).toLocaleString()
                }
              />
            )}
          </Line>
        ))}
        {payload.showLegend ? <ChartLegend content={<ChartLegendContent />} /> : null}
      </LineChart>
    </ChartCard>
  )
}
