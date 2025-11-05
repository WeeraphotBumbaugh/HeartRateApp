//
//  Metrics.swift
//  HeartRateApp
//
//
import SwiftUI
#if os(watchOS)
import WatchKit
#endif

enum Metrics {
    static func ringDiameter() -> CGFloat {
        #if os(watchOS)
        let b = WKInterfaceDevice.current().screenBounds
        let minDim = min(b.width, b.height)
        return min(minDim * 0.55, 120)   // was 0.70,150
        #else
        return 240
        #endif
    }

    static func ringLineWidth(for diameter: CGFloat) -> CGFloat {
        max(6, diameter * 0.075)         // thinner stroke
    }

    static func bpmFont(for diameter: CGFloat) -> CGFloat {
        diameter * 0.30                  // smaller numerals
    }

    static func unitFont(for diameter: CGFloat) -> CGFloat {
        diameter * 0.11
    }
}
