import SwiftUI

// PandaView only handles entry animation.
// All dismiss logic lives in PandaWindowController to avoid
// SwiftUI state mutations conflicting with window deallocation.
struct PandaView: View {
    @State private var scaleX: CGFloat = 0.01
    @State private var scaleY: CGFloat = 0.01
    @State private var textOpacity: Double = 0
    @State private var wobble: Double = 0
    @State private var bounceOffset: CGFloat = 0
    @State private var backgroundOpacity: Double = 0

    var body: some View {
        ZStack {
            Color.black.opacity(backgroundOpacity)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                ZStack {
                    Text("🐼")
                        .font(.system(size: 200))
                        .blur(radius: 20)
                        .opacity(0.3)
                        .offset(y: 16)
                        .scaleEffect(x: scaleX, y: scaleY)

                    Text("🐼")
                        .font(.system(size: 200))
                        .scaleEffect(x: scaleX, y: scaleY)
                        .rotationEffect(.degrees(wobble))
                        .offset(y: bounceOffset)
                }

                VStack(spacing: 10) {
                    Text("🎋 Time's Up! 🎋")
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.6), radius: 4, x: 0, y: 2)

                    Text("The panda demands you take a break.")
                        .font(.system(size: 22, design: .rounded))
                        .foregroundColor(.white.opacity(0.9))

                    Text("🍵  stretch  •  breathe  •  snack  🍵")
                        .font(.system(size: 18, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.top, 2)
                }
                .opacity(textOpacity)
            }
        }
        .onAppear {
            animateIn()
        }
    }

    private func animateIn() {
        withAnimation(.easeOut(duration: 0.3)) {
            backgroundOpacity = 0.55
        }
        // Phase 1: squash tall & thin
        withAnimation(.easeOut(duration: 0.18)) {
            scaleX = 0.35
            scaleY = 1.7
        }
        // Phase 2: spring pop to full size
        withAnimation(.spring(response: 0.35, dampingFraction: 0.38).delay(0.18)) {
            scaleX = 1.0
            scaleY = 1.0
        }
        withAnimation(.easeIn(duration: 0.4).delay(0.55)) {
            textOpacity = 1.0
        }
        withAnimation(.easeInOut(duration: 0.12).repeatCount(6, autoreverses: true).delay(0.2)) {
            wobble = 22
        }
        // No float animation — a long repeatCount with a delay creates a Core
        // Animation transaction that can still be in-flight when the window
        // tears down, causing objc_release to crash on a freed layer.
    }
}
