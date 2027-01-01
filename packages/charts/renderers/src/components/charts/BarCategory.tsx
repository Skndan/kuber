import { Bar, BarChart, CartesianGrid, Cell, LabelList, XAxis, YAxis } from "recharts"

import { ChartCard } from "@/components/chart-card"
import { ChartConfig, ChartLegend, ChartLegendContent } from "@/components/ui/chart"
import { chartTooltip } from "@/lib/chart-parts"
import { useFlutterChart } from "@/lib/flutter-bridge"
import {
  BarCategoryPayload,
  categoryTick,
  chartConfigFromSeries,
  demoCategoryPayload,
} from "@/types/chart-data"

const defaultPayload: BarCategoryPayload = {
  ...demoCategoryPayload,
  title: "Bar Chart",
}

const formatValue = (value: unknown) => Number(value).toLocaleString()

/** Rounds only the outer corners of a stack, and every corner otherwise. */
function barRadius(
  index: number,
  count: number,
  stacked: boolean,
  horizontal: boolean,
): number | [number, number, number, number] {
  if (!stacked || count === 1) return count === 1 ? 8 : 4
  const first = index === 0
  const last = index === count - 1
  if (horizontal) return [first ? 4 : 0, last ? 4 : 0, last ? 4 : 0, first ? 4 : 0]
  return [last ? 4 : 0, last ? 4 : 0, first ? 4 : 0, first ? 4 : 0]
}

export default function BarCategory() {
  const payload = useFlutterChart(defaultPayload)
  const config = chartConfigFromSeries(payload.series, payload.colors) as ChartConfig
  const horizontal = Boolean(payload.horizontal)
  const stacked = Boolean(payload.stacked)
  const inside = payload.labels === "inside"
  const outside = payload.labels === "outside"
  const tick = categoryTick(payload.tickLength)

  return (
    <ChartCard payload={payload} config={config}>
      <BarChart
        accessibilityLayer
        data={payload.data}
        layout={horizontal ? "vertical" : "horizontal"}
        margin={{
          top: !horizontal && payload.labels !== "none" ? 24 : 8,
          right: horizontal && payload.labels !== "none" ? 52 : 8,
          left: 8,
        }}
      >
        {payload.showGrid === false ? null : (
          <CartesianGrid vertical={horizontal} horizontal={!horizontal} />
        )}
        {horizontal ? (
          <XAxis type="number" hide />
        ) : (
          <XAxis
            dataKey={payload.xKey}
            tickLine={false}
            axisLine={false}
            tickMargin={10}
            tickFormatter={tick}
          />
        )}
        {horizontal ? (
          <YAxis
            type="category"
            dataKey={payload.xKey}
            tickLine={false}
            axisLine={false}
            tickMargin={8}
            width={payload.tickLength ? 40 : 80}
            tickFormatter={tick}
            hide={inside}
          />
        ) : null}
        {chartTooltip(config, payload.tooltip, {
          totalKeys: payload.series.map((series) => series.key),
        })}
        {payload.series.map((series, seriesIndex) => (
          <Bar
            key={series.key}
            dataKey={series.key}
            fill={`var(--color-${series.key})`}
            stackId={stacked ? "a" : undefined}
            isAnimationActive={payload.animate !== false}
            radius={barRadius(seriesIndex, payload.series.length, stacked, horizontal)}
          >
            {payload.data.map((item, index) => {
              const negative = Number(item[series.key]) < 0
              const fill =
                negative && payload.negativeColor
                  ? payload.negativeColor
                  : String(item.fill ?? `var(--color-${series.key})`)
              return (
                <Cell
                  key={index}
                  fill={fill}
                  {...(index === payload.activeIndex
                    ? { fillOpacity: 0.8, stroke: fill, strokeWidth: 2, strokeDasharray: 4 }
                    : {})}
                />
              )
            })}
            {inside ? (
              <LabelList
                dataKey={payload.xKey}
                position={horizontal ? "insideLeft" : "insideTop"}
                offset={8}
                className="fill-card"
                fontSize={12}
                formatter={tick}
              />
            ) : null}
            {outside || inside ? (
              <LabelList
                dataKey={series.key}
                position={horizontal ? "right" : "top"}
                offset={8}
                className="fill-foreground"
                fontSize={12}
                formatter={formatValue}
              />
            ) : null}
          </Bar>
        ))}
        {payload.showLegend ? <ChartLegend content={<ChartLegendContent />} /> : null}
      </BarChart>
    </ChartCard>
  )
}
