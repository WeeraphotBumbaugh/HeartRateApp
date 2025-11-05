//
//  LiveHeartRateService.swift
//  HeartRateApp
//
//
import Foundation
import HealthKit
import Combine

final class LiveHeartRateService: NSObject, HeartRateService {
    private let store = HKHealthStore()
    private let subject = PassthroughSubject<Int, Never>()
    private var anchor: HKQueryAnchor?
    private var observerQuery: HKObserverQuery?
    private var anchoredQuery: HKAnchoredObjectQuery?

    var bpmPublisher: AnyPublisher<Int, Never> { subject.eraseToAnyPublisher() }

    func requestAuthorization() async throws {
        guard let hr = HKObjectType.quantityType(forIdentifier: .heartRate) else { throw NSError(domain: "HealthKit", code: 1) }
        try await store.requestAuthorization(toShare: [], read: [hr])
    }

    func start() async throws {
        guard let hr = HKObjectType.quantityType(forIdentifier: .heartRate) else { return }

        // Observer wakes our anchored query for incremental updates
        observerQuery = HKObserverQuery(sampleType: hr, predicate: nil) { [weak self] _, _, error in
            if let error { print("Observer error:", error) }
            self?.runAnchoredQuery()
        }
        if let q = observerQuery { store.execute(q) }

        runAnchoredQuery() // prime with recent data
    }

    private func runAnchoredQuery() {
        guard let hr = HKObjectType.quantityType(forIdentifier: .heartRate) else { return }
        let startDate = Date().addingTimeInterval(-60 * 10)
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: nil, options: .strictStartDate)

        anchoredQuery = HKAnchoredObjectQuery(type: hr,
                                              predicate: predicate,
                                              anchor: anchor,
                                              limit: HKObjectQueryNoLimit) { [weak self] _, samples, _, newAnchor, error in
            if let error { print("Anchored init error:", error) }
            self?.anchor = newAnchor
            self?.emit(from: samples)
        }

        anchoredQuery?.updateHandler = { [weak self] _, samples, _, newAnchor, error in
            if let error { print("Anchored update error:", error) }
            self?.anchor = newAnchor
            self?.emit(from: samples)
        }

        if let q = anchoredQuery { store.execute(q) }
    }

    private func emit(from samples: [HKSample]?) {
        guard let samples = samples as? [HKQuantitySample] else { return }
        let unit = HKUnit.count().unitDivided(by: .minute())
        if let last = samples.last {
            subject.send(Int(last.quantity.doubleValue(for: unit).rounded()))
        }
    }

    func stop() {
        if let q = observerQuery { store.stop(q) }
        if let q = anchoredQuery { store.stop(q) }
        observerQuery = nil
        anchoredQuery = nil
    }
}
