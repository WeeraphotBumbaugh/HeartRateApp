//
//  HeartRateVM.swift
//  HeartRateApp
//
//
import Foundation
import Combine
import SwiftUI

@MainActor
final class HeartRateVM: ObservableObject {
    @Published var bpm: Int = 0
    @Published var status: String = "Idle"
    @Published var isRunning = false

    @AppStorage("hr_low") var low: Int = 55
    @AppStorage("hr_high") var high: Int = 140

    private let service: HeartRateService
    private var bag = Set<AnyCancellable>()

    init(service: HeartRateService) {
        self.service = service
        service.bpmPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] value in
                self?.bpm = value
                self?.status = self?.feedback(for: value) ?? ""
            }
            .store(in: &bag)
    }

    func authorize() async {
        do {
            try await service.requestAuthorization()
            status = "Authorized"
        } catch {
            status = "Authorization failed"
        }
    }

    @MainActor
    func start() async {
        guard !isRunning else { return }
        do {
            // Safe to call even if already authorized; no-op on Demo
            try? await service.requestAuthorization()
            try await service.start()
            isRunning = true
            status = feedback(for: bpm)
        } catch {
            status = "Start failed"
        }
    }

    func stop() {
        service.stop()
        isRunning = false
        status = "Stopped"
    }

    func ringColor(for value: Int) -> Color {
        if value == 0 { return .gray }
        if value <= low { return .blue }
        if value >= high { return .red }
        return .green
    }

    var progress: Double {
        // Map 40...180 bpm => 0...1
        let clamped = Double(min(max(bpm, 40), 180))
        return (clamped - 40) / 140.0
    }

    private func feedback(for v: Int) -> String {
        if v == 0 { return "Waiting for data" }
        if v <= low { return "Low. Take a breather." }
        if v >= high { return "High. Slow down." }
        return "In range."
    }
}
