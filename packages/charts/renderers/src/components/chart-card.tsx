import * as React from "react"
import { TrendingUp } from "lucide-react"

import {
  Card,
  CardContent,
  CardDescription,
  CardFooter,
  CardHeader,
  CardTitle,
} from "@/components/ui/card"
import { ChartConfig, ChartContainer } from "@/components/ui/chart"
import { cn } from "@/lib/utils"
import type { BaseChartPayload } from "@/types/chart-data"

/** Optional card, header, and footer around a single Recharts chart. */
export function ChartCard({
  payload,
  config,
  centered = false,
  children,
}: {
  payload: BaseChartPayload
  config: ChartConfig
  centered?: boolean
  children: React.ComponentProps<typeof ChartContainer>["children"]
}) {
  if (payload.bare) {
    return (
      <>
        {/* The page is normally painted in the host's surface color. */}
        <style>{"body { background: transparent }"}</style>
        <ChartContainer config={config} className="h-full">
          {children}
        </ChartContainer>
      </>
    )
  }

  return (
    <Card>
      {payload.title || payload.description ? (
        <CardHeader className={cn(centered && "justify-items-center text-center")}>
          {payload.title ? <CardTitle>{payload.title}</CardTitle> : null}
          {payload.description ? (
            <CardDescription>{payload.description}</CardDescription>
          ) : null}
        </CardHeader>
      ) : null}
      <CardContent className="px-4">
        <ChartContainer config={config}>{children}</ChartContainer>
      </CardContent>
      {payload.footerTitle || payload.footerDescription ? (
        <CardFooter
          className={cn("flex-col gap-2 text-sm", centered ? "text-center" : "items-start")}
        >
          {payload.footerTitle ? (
            <div className="flex items-center gap-2 font-medium leading-none">
              {payload.footerTitle} <TrendingUp className="h-4 w-4" />
            </div>
          ) : null}
          {payload.footerDescription ? (
            <div className="leading-none text-muted-foreground">
              {payload.footerDescription}
            </div>
          ) : null}
        </CardFooter>
      ) : null}
    </Card>
  )
}
