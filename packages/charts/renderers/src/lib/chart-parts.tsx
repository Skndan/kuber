import * as React from "react"

import {
  ChartConfig,
  ChartTooltip,
  ChartTooltipContent,
} from "@/components/ui/chart"
import type { ChartDatum, TooltipOptions } from "@/types/chart-data"

// These return elements instead of being components: Recharts finds its
// children by type, so a wrapper component would be ignored.

/** Tooltip configured from Flutter. `totalKeys` are the values summed by `showTotal`. */
export function chartTooltip(
  config: ChartConfig,
  options: TooltipOptions | null | undefined,
  { totalKeys = [], hideLabel = false }: { totalKeys?: string[]; hideLabel?: boolean } = {},
) {
  const indicator = options?.indicator ?? "dot"
  const prefix = options?.valuePrefix ?? ""
  const suffix = options?.valueSuffix ?? ""
  const showTotal = Boolean(options?.showTotal) && totalKeys.length > 1
  const needsFormatter = Boolean(prefix || suffix || showTotal)
  const locale = options?.locale ?? undefined
  const format = (value: unknown) =>
    `${prefix}${Number(value).toLocaleString(locale)}${suffix}`

  return (
    <ChartTooltip
      cursor={false}
      defaultIndex={options?.defaultIndex ?? undefined}
      content={
        <ChartTooltipContent
          hideLabel={hideLabel || options?.hideLabel}
          hideIndicator={indicator === "none"}
          // A dashed or line indicator nests the label, which a formatter skips.
          indicator={indicator === "none" || needsFormatter ? "dot" : indicator}
          formatter={
            needsFormatter
              ? (value, name, item, index) => {
                  const row = item.payload as ChartDatum
                  const color = row.fill ?? item.color
                  const itemConfig = config[String(name)]
                  const Icon = itemConfig?.icon
                  return (
                    <>
                      {Icon ? (
                        <Icon />
                      ) : indicator === "none" ? null : (
                        <div
                          className={
                            indicator === "dot"
                              ? "h-2.5 w-2.5 shrink-0 rounded-[2px]"
                              : "h-2.5 w-0 shrink-0 border-2"
                          }
                          style={{
                            background: indicator === "dot" ? String(color) : undefined,
                            borderColor: String(color),
                            borderStyle: indicator === "dashed" ? "dashed" : "solid",
                          }}
                        />
                      )}
                      <span className="text-muted-foreground">
                        {itemConfig?.label ?? name}
                      </span>
                      <span className="ml-auto pl-2 font-mono font-medium tabular-nums text-foreground">
                        {format(value)}
                      </span>
                      {showTotal && index === totalKeys.length - 1 ? (
                        <div className="mt-1 flex basis-full items-center border-t pt-1.5 font-medium text-foreground">
                          Total
                          <span className="ml-auto pl-2 font-mono tabular-nums">
                            {format(
                              totalKeys.reduce((sum, key) => sum + Number(row[key] ?? 0), 0),
                            )}
                          </span>
                        </div>
                      ) : null}
                    </>
                  )
                }
              : undefined
          }
        />
      }
    />
  )
}

/** Large value with a caption, centred in a pie or radial chart. */
export function renderCenterLabel(
  viewBox: unknown,
  value: string,
  caption: string,
): React.ReactElement | null {
  const { cx, cy } = (viewBox ?? {}) as { cx?: number; cy?: number }
  if (cx === undefined || cy === undefined) return null
  return (
    <text x={cx} y={cy} textAnchor="middle" dominantBaseline="middle">
      <tspan x={cx} y={cy - 4} className="fill-foreground text-2xl font-bold">
        {value}
      </tspan>
      <tspan x={cx} y={cy + 18} className="fill-muted-foreground">
        {caption}
      </tspan>
    </text>
  )
}
