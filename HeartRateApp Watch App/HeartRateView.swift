//
//  HeartRateView.swift
//  HeartRateApp
//
//
import SwiftUI

struct HeartRateView: View {
    @EnvironmentObject var vm: HeartRateVM

    private var d: CGFloat { Metrics.ringDiameter() }
    private var lw: CGFloat { Metrics.ringLineWidth(for: d) }

    var body: some View {
        NavigationStack {
            VStack(spacing: spacing) {
                HeartRing(bpm: vm.bpm,
                          progress: vm.progress,
                          color: vm.ringColor(for: vm.bpm),
                          diameter: d,
                          lineWidth: lw,
                          bpmFontSize: Metrics.bpmFont(for: d),
                          unitFontSize: Metrics.unitFont(for: d))

                Text(vm.status)
                    .font(statusFont)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)

                thresholdsCompact

                controlsCompact
            }
            .padding(padding)
            .navigationTitle("Heart")
            .navigationBarTitleDisplayMode(.inline)   // shrink title on watch
        }
    }

    // Compact thresholds row
    private var thresholdsCompact: some View {
        HStack(spacing: hSpacing) {
            VStack(spacing: 2) {
                Text("Low").font(labelFont)
                CompactStepper(value: $vm.low, range: 40...(vm.high - 1))
            }
            VStack(spacing: 2) {
                Text("High").font(labelFont)
                CompactStepper(value: $vm.high, range: (vm.low + 1)...200)
            }
        }
    }

    // Compact buttons row
    private var controlsCompact: some View {
        HStack(spacing: hSpacing) {
            Button("Auth") { Task { await vm.authorize() } }
                .buttonStyle(.bordered)
                .font(buttonFont)

            if vm.isRunning {
                Button("Stop") { vm.stop() }
                    .buttonStyle(.borderedProminent)
                    .font(buttonFont)
            } else {
                Button("Start") { Task { await vm.start() } }
                    .buttonStyle(.borderedProminent)
                    .font(buttonFont)
            }
        }
    }

    // MARK: sizing presets
    #if os(watchOS)
    private var spacing: CGFloat { 6 }
    private var hSpacing: CGFloat { 8 }
    private var padding: CGFloat { 8 }
    private var statusFont: Font { .caption2 }
    private var labelFont: Font { .caption2 }
    private var valueFont: Font { .caption2 }
    private var buttonFont: Font { .caption2 }
    #else
    private var spacing: CGFloat { 20 }
    private var hSpacing: CGFloat { 16 }
    private var padding: CGFloat { 20 }
    private var statusFont: Font { .callout }
    private var labelFont: Font { .caption }
    private var valueFont: Font { .caption2 }
    private var buttonFont: Font { .body }
    #endif
}

// A tiny +/- control that fits watch screens better than Stepper.
struct CompactStepper: View {
    @Binding var value: Int
    let range: ClosedRange<Int>

    var body: some View {
        HStack(spacing: 6) {
            CircleButton(system: "minus") {
                if value > range.lowerBound { value -= 1 }
            }
            Text("\(value)")
                .font(.caption2).monospacedDigit().frame(minWidth: 26)
            CircleButton(system: "plus") {
                if value < range.upperBound { value += 1 }
            }
        }
    }

    private struct CircleButton: View {
        let system: String
        let action: () -> Void
        var body: some View {
            Button(action: action) {
                Image(systemName: system)
                    .font(.caption2.weight(.semibold))
                    .frame(width: 26, height: 26)
            }
            .buttonStyle(.bordered)
            .controlSize(.mini)
        }
    }
}
