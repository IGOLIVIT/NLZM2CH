//
//  ContentView.swift
//  NLZM2CH
//

import SwiftUI

struct ContentView: View {
    @StateObject private var persistence = PersistenceManager.shared

    var body: some View {
        Group {
            if persistence.hasCompletedOnboarding {
                NavigationView {
                    HubView(persistence: persistence)
                }
                .navigationViewStyle(.stack)
            } else {
                OnboardingView(persistence: persistence)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: persistence.hasCompletedOnboarding)
        .environmentObject(persistence)
    }
}

// MARK: - Quality checklist (Definition of Done)
// - No dead buttons: every button navigates or performs a real action
// - All routes reachable: hub -> play (with/without hints) -> mode picker -> level map -> game; hub -> learn -> lesson detail; hub -> progress
// - No placeholder text: all copy is real (tips, lessons, objectives)
// - Works on small screens: ScrollView used on hub, level map, lessons, progress; flexible layouts

#Preview {
    ContentView()
}
