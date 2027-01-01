import {
  Label,
  LabelList,
  PolarAngleAxis,
  PolarGrid,
  PolarRadiusAxis,
  RadialBar,
  RadialBarChart,
} from "recharts"

import { ChartCard } from "@/components/chart-card"
import { ChartConfig, ChartLegend, ChartLegendContent } from "@/components/ui/chart"
import { chartTooltip, renderCenterLabel } from "@/lib/chart-parts"
import { useFlutterChart } from "@/lib/flutter-bridge"
import {
  chartConfigFromSeries,
  demoSegmentPayload,
  RadialCardPayload,
} from "@/types/chart-data"

const defaultPayload: RadialCardPayload = {
  ...demoSegmentPayload,
  title: "Radial Chart",
}

export default function RadialCard() {
  const payload = useFlutterChart(defaultPayload)
  const { nameKey, valueKey } = payload
  const config = chartConfigFromSeries(payload.segments, payload.colors) as ChartConfig
  const data = payload.data.map((item) => ({
    ...item,
    fill: `var(--color-${item[nameKey]})`,
  }))
  const total = payload.data.reduce((sum, item) => sum + Number(item[valueKey]), 0)
  const single = data.length === 1

  return (
    <ChartCard payload={payload} config={config} centered>
      <RadialBarChart
        data={data}
        startAngle={payload.startAngle ?? 90}
        endAngle={payload.endAngle ?? -270}
        innerRadius={single ? "68%" : "30%"}
        outerRadius={single ? "92%" : "100%"}
      >
        {chartTooltip(config, payload.tooltip, { hideLabel: true })}
        {payload.showGrid ? <PolarGrid gridType="circle" /> : null}
        {payload.maxValue ? (
          <PolarAngleAxis
            type="number"
            domain={[0, payload.maxValue]}
            tick={false}
            axisLine={false}
          />
        ) : null}
        <RadialBar
          dataKey={valueKey}
          background={payload.showTrack !== false}
          cornerRadius={single ? 10 : 4}
        >
          {payload.showLabels ? (
            <LabelList
              position="insideStart"
              dataKey={nameKey}
              className="fill-background"
              fontSize={11}
              formatter={(key: unknown) => String(config[String(key)]?.label ?? key)}
            />
          ) : null}
        </RadialBar>
        {payload.centerLabel ? (
          <PolarRadiusAxis tick={false} tickLine={false} axisLine={false}>
            <Label
              content={({ viewBox }) =>
                renderCenterLabel(viewBox, total.toLocaleString(), payload.centerLabel ?? "")
              }
            />
          </PolarRadiusAxis>
        ) : null}
        {payload.showLegend ? (
          <ChartLegend
            content={<ChartLegendContent nameKey={nameKey} />}
            className="flex-wrap gap-x-4 gap-y-1"
          />
        ) : null}
      </RadialBarChart>
    </ChartCard>
  )
}
