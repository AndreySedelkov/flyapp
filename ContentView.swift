import SwiftUI

struct ContentView: View {
    @StateObject private var vm = PlaybackViewModel()
    @State private var showSidebar = false

    var body: some View {
        ZStack(alignment: .bottom) {
            MapView(vm: vm)
                .ignoresSafeArea()

            // Flight list button — top right
            VStack {
                HStack {
                    Spacer()
                    Button {
                        showSidebar = true
                    } label: {
                        Image(systemName: "list.bullet")
                            .padding(11)
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .padding(.trailing, 14)
                }
                .padding(.top, 56)
                Spacer()
            }

            // Bottom HUD
            VStack(spacing: 8) {
                FlightInfoCard(vm: vm)
                PlaybackControls(vm: vm)
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 20)
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showSidebar) {
            FlightSidebar(vm: vm)
                .presentationDetents([.medium, .large])
        }
    }
}
