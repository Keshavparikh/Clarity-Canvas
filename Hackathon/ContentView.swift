//
//  ContentView.swift
//  Syllabus Survivor
//
//  Root view — routes between Login → Authenticating → Dashboard.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var vm = SyllabusViewModel()

    var body: some View {
        Group {
            if vm.isAuthenticating {
                AuthenticatingView()
                    .transition(.opacity)

            } else if vm.isAuthenticated {
                NavigationStack {
                    DashboardView(vm: vm)
                }
                .transition(.opacity)

            } else {
                LoginView(vm: vm)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: vm.isAuthenticated)
        .animation(.easeInOut(duration: 0.3), value: vm.isAuthenticating)
        .preferredColorScheme(.light) // Light mode only — matches design spec
    }
}

#Preview { ContentView() }
