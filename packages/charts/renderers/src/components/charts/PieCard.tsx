import * as React from "react"
import { Label, LabelList, Pie, PieChart, Sector } from "recharts"
import type { PieSectorDataItem } from "recharts/types/polar/Pie"

import { ChartCard } from "@/components/chart-card"
import { ChartConfig, ChartLegend, ChartLegendContent } from "@/components/ui/chart"
import { chartTooltip, renderCenterLabel } from "@/lib/chart-parts"
import { useFlutterChart } from "@/lib/flutter-bridge"
import {
  chartConfigFromSeries,
  ChartDatum,
  demoSegmentPayload,
  PieCardPayload,
} from "@/types/chart-data"

const defaultPayload: PieCardPayload = {
  ...demoSegmentPayload,
  title: "Pie Chart",
}

export default function PieCard() {
  const payload = useFlutterChart(defaultPayload)
  const { nameKey, valueKey } = payload
  const [activeKey, setActiveKey] = React.useState(payload.activeKey ?? null)

  React.useEffect(() => {
    setActiveKey(payload.activeKey ?? null)
  }, [payload.activeKey])

  const config = chartConfigFromSeries(payload.segments, payload.colors) as ChartConfig
  const withFill = (rows: ChartDatum[]) =>
    rows.map((item) => ({ ...item, fill: `var(--color-${item[nameKey]})` }))
  const data = withFill(payload.data)
  const innerData = payload.innerData?.length ? withFill(payload.innerData) : null

  const activeIndex = payload.data.findIndex((item) => item[nameKey] === activeKey)
  const active = activeIndex < 0 ? null : payload.data[activeIndex]
  const total = payload.data.reduce((sum, item) => sum + Number(item[valueKey]), 0)
  const labelOf = (key: unknown) => String(config[String(key)]?.label ?? key)
  const inside = payload.labels === "inside"

  return (
    <ChartCard payload={payload} config={config} centered>
      <PieChart>
        {chartTooltip(config, payload.tooltip, { hideLabel: true })}
        {innerData ? (
          <Pie data={innerData} dataKey={valueKey} nameKey={nameKey} outerRadius="50%" />
        ) : null}
        <Pie
          data={data}
          dataKey={valueKey}
          nameKey={nameKey}
          innerRadius={innerData ? "60%" : payload.donut ? "50%" : 0}
          outerRadius={payload.labels === "outside" ? "72%" : "85%"}
          // Recharts draws a white outline between slices unless it is removed.
          stroke={payload.separators === false ? "none" : "var(--card)"}
          strokeWidth={payload.separators === false ? 0 : 2}
          label={
            payload.labels === "outside"
              ? ({ x, y, textAnchor, value }) => (
                  <text
                    x={x}
                    y={y}
                    textAnchor={textAnchor}
                    dominantBaseline="central"
                    className="fill-foreground"
                    fontSize={12}
                  >
                    {Number(value).toLocaleString()}
                  </text>
                )
              : false
          }
          labelLine={payload.labels === "outside" && payload.labelLines !== false}
          activeIndex={activeIndex < 0 ? undefined : activeIndex}
          activeShape={({ outerRadius = 0, ...props }: PieSectorDataItem) => (
            <g>
              <Sector {...props} outerRadius={outerRadius + 8} />
              {payload.selectable ? (
                <Sector
                  {...props}
                  innerRadius={outerRadius + 11}
                  outerRadius={outerRadius + 17}
                />
              ) : null}
            </g>
          )}
          onClick={
            payload.selectable
              ? (_, index) => setActiveKey(String(payload.data[index]?.[nameKey]))
              : undefined
          }
        >
          {inside ? (
            <LabelList
              dataKey={nameKey}
              className="fill-background"
              stroke="none"
              fontSize={12}
              formatter={labelOf}
            />
          ) : null}
          {payload.centerLabel || payload.selectable ? (
            <Label
              content={({ viewBox }) =>
                renderCenterLabel(
                  viewBox,
                  Number(active?.[valueKey] ?? total).toLocaleString(),
                  active ? labelOf(active[nameKey]) : (payload.centerLabel ?? "Total"),
                )
              }
            />
          ) : null}
        </Pie>
        {payload.showLegend ? (
          <ChartLegend
            content={<ChartLegendContent nameKey={nameKey} />}
            className="flex-wrap gap-x-4 gap-y-1"
          />
        ) : null}
      </PieChart>
    </ChartCard>
  )
}
