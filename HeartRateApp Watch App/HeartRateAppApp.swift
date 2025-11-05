//
//  HeartRateAppApp.swift
//  HeartRateApp Watch App
//
//
import SwiftUI

@main
struct HeartLiveApp: App {
    @StateObject private var vm = HeartRateVM(service: makeHeartRateService())

    var body: some Scene {
        WindowGroup {
            HeartRateView()
                .environmentObject(vm)
        }
    }
}
