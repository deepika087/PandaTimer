import SwiftUI

struct ContentView: View {
    @StateObject private var vm = TimerViewModel()
    @FocusState private var inputFocused: Bool

    var body: some View {
        VStack(spacing: 14) {
            Group {
                if vm.isRunning || vm.remainingSeconds > 0 {
                    Text(vm.timeDisplay)
                        .font(.system(size: 52, weight: .bold, design: .monospaced))
                        .foregroundColor(vm.isLowTime ? .red : .primary)
                        .animation(.easeInOut(duration: 0.3), value: vm.isLowTime)
                } else {
                    Text(vm.inputDisplay)
                        .font(.system(size: 52, weight: .bold, design: .monospaced))
                        .foregroundColor(inputFocused ? .primary : .secondary)
                        .focusable()
                        .focused($inputFocused)
                        .focusEffectDisabled()
                        .onKeyPress(characters: .decimalDigits) { press in
                            if let d = Int(press.characters) { vm.pushDigit(d) }
                            return .handled
                        }
                        .onKeyPress(.delete) {
                            vm.popDigit()
                            return .handled
                        }
                        .onTapGesture {
                            inputFocused = true
                        }
                }
            }
            .frame(height: 70)

            HStack(spacing: 10) {
                Button(vm.isRunning ? "Stop" : "Start") {
                    vm.toggleStartStop()
                }
                .buttonStyle(.borderedProminent)
                .tint(vm.isRunning ? .orange : .accentColor)
                .disabled(!vm.canStart)

                Button("Reset") {
                    vm.reset()
                }
                .buttonStyle(.bordered)
                .disabled(!vm.isRunning && vm.remainingSeconds == 0)

                Button("Exit") {
                    NSApp.terminate(nil)
                }
                .buttonStyle(.bordered)
                .foregroundColor(.red)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .frame(width: 340, height: 145)
        .onChange(of: vm.showPanda) { newValue in
            if newValue {
                PandaWindowController.shared.show {
                    vm.showPanda = false
                }
            }
        }
    }
}
