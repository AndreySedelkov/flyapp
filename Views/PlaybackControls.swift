import SwiftUI
import UniformTypeIdentifiers

struct PlaybackControls: View {
    @ObservedObject var vm: PlaybackViewModel
    @State private var showFilePicker = false

    var body: some View {
        VStack(spacing: 10) {
            // Scrubber
            Slider(
                value: Binding(get: { vm.progress }, set: { vm.seek(to: $0) }),
                in: 0...1
            )
            .tint(.cyan)

            // Buttons + speed
            HStack(spacing: 14) {
                Button(action: vm.reset) {
                    Image(systemName: "backward.end.fill")
                        .frame(width: 28)
                }

                Button(action: vm.togglePlayPause) {
                    Image(systemName: vm.isPlaying ? "pause.fill" : "play.fill")
                        .font(.title3)
                        .frame(width: 28)
                }

                Picker("", selection: $vm.speed) {
                    ForEach(vm.speedOptions, id: \.value) { opt in
                        Text(opt.label).tag(opt.value)
                    }
                }
                .pickerStyle(.segmented)

                Spacer()

                Button(action: { showFilePicker = true }) {
                    Image(systemName: "plus.circle")
                }
            }
            .buttonStyle(.borderless)
        }
        .padding(12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .fileImporter(
            isPresented: $showFilePicker,
            allowedContentTypes: [.commaSeparatedText],
            allowsMultipleSelection: false
        ) { result in
            guard let url = try? result.get().first,
                  url.startAccessingSecurityScopedResource() else { return }
            defer { url.stopAccessingSecurityScopedResource() }
            if let text = try? String(contentsOf: url, encoding: .utf8) {
                vm.loadCSV(content: text)
            }
        }
    }
}
