//
//  HeartRing.swift
//  HeartRateApp
//
//
import SwiftUI

struct HeartRing: View {
    let bpm: Int
    let progress: Double
    let color: Color
    let diameter: CGFloat
    let lineWidth: CGFloat
    let bpmFontSize: CGFloat
    let unitFontSize: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .stroke(.gray.opacity(0.22), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.25), value: progress)

            VStack(spacing: 0) {
                Text("\(bpm)")
                    .font(.system(size: bpmFontSize, weight: .bold, design: .rounded))
                    .monospacedDigit()
                Text("bpm")
                    .font(.system(size: unitFontSize, weight: .regular, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            .minimumScaleFactor(0.7)
        }
        .frame(width: diameter, height: diameter)
        .accessibilityLabel("Heart rate \(bpm) beats per minute")
    }
}
