//
//  LatencyView.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/19/26.
//

#if os(iOS)

import SwiftUI
import Charts

struct LatencyView: View {

    @Bindable var vm: ViewModel
    private let window: TimeInterval = 10

    private struct Point: Identifiable {
        let id = UUID()
        let time: Date
        let ms: Double
        let series: String
    }

    private enum Stage { case received, decoded }

    private func points(_ stage: Stage) -> [Point] {
        func map(_ samples: [LatencySample], _ name: String) -> [Point] {
            samples.map {
                Point(time: $0.timestamp,
                      ms: stage == .received ? $0.receivedLatency : $0.decodedLatency,
                      series: name)
            }
        }
        return map(vm.audioLatency, "Audio") + map(vm.videoLatency, "Video")
    }

    private func chart(_ title: String, _ stage: Stage, now: Date) -> some View {
        Chart(points(stage)) { p in
            LineMark(
                x: .value("Time", p.time),
                y: .value("Latency (ms)", p.ms),
                series: .value("Series", p.series)
            )
            .foregroundStyle(by: .value("Series", p.series))
            .lineStyle(StrokeStyle(lineWidth: 1.5))
        }
        .chartForegroundStyleScale(["Audio": Color.green, "Video": Color.purple])
        .chartXAxis(.hidden)
        .chartXScale(domain: now.addingTimeInterval(-window)...now)
        .chartYAxis {
            AxisMarks { value in
                AxisGridLine()
                AxisValueLabel()
                    .foregroundStyle(.white.opacity(0.3))   // or .primary
                    .font(.caption2)
            }
        }
        .chartYAxisLabel(position: .top) {
            Text(title)
                .font(.caption2.bold())
                .foregroundStyle(.white.opacity(0.5))
        }
        .chartLegend(.hidden)
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.25)) { context in
            VStack(spacing: 0) {
                chart("Received (ms)", .received, now: context.date)
                chart("Decoded (ms)",  .decoded,  now: context.date)
            }
            .frame(width: 200, height: 200)
        }
        .frame(width: 200, height: 200)
        .background(.black.opacity(0.4))
    }
}

#endif
