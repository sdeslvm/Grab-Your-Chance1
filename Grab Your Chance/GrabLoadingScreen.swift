import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Enhanced, modern loading overlay (image-free)

struct GrabLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var rotateGloss = false
    @State private var pulse = false
    var progressPercentage: Int { max(0, min(100, Int(progress * 100))) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Subtle animated gradient background
                LinearGradient(
                    colors: [Color.black, Color.blue.opacity(0.35), Color.purple.opacity(0.35), Color.black],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                .overlay(
                    RadialGradient(colors: [Color.cyan.opacity(0.15), .clear], center: .center, startRadius: 0, endRadius: max(geo.size.width, geo.size.height) * 0.8)
                )

                VStack(spacing: 24) {
                    Spacer()

                    // Modern progress ring
                    GrabProgressRing(value: progress)
                        .frame(width: min(geo.size.width, geo.size.height) * 0.42,
                               height: min(geo.size.width, geo.size.height) * 0.42)
                        .scaleEffect(pulse ? 1.02 : 1.0)
                        .shadow(color: Color.cyan.opacity(0.25), radius: 16, y: 0)
                        .onAppear {
                            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                                pulse = true
                            }
                        }

                    // English status text
                    VStack(spacing: 8) {
                        Text("Loading \(progressPercentage)%")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(.white)
                            .shadow(radius: 1)
                        Text("Please wait…")
                            .font(.system(size: 15, weight: .regular))
                            .foregroundColor(.white.opacity(0.8))
                    }

                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)
                .padding(.horizontal, 24)
            }
        }
    }
}

// MARK: - Background provider (image-free)

struct GrabBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        LinearGradient(
            colors: [Color.black, Color.indigo.opacity(0.35), Color.black],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Circular gradient progress ring

struct GrabProgressRing: View {
    let value: Double
    @State private var animatedValue: Double = 0
    @State private var glossRotation: Angle = .degrees(0)

    var clampedValue: Double { max(0.0, min(1.0, value)) }

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let lineWidth = size * 0.08

            ZStack {
                // Track
                Circle()
                    .stroke(Color.white.opacity(0.1), lineWidth: lineWidth)

                // Progress stroke with multi-color gradient
                Circle()
                    .trim(from: 0, to: animatedValue)
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: [
                                Color.cyan, Color.blue, Color.purple, Color.pink, Color.cyan
                            ]),
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.35), value: animatedValue)

                // Rotating gloss highlight
                Circle()
                    .trim(from: 0.0, to: 0.12)
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: [Color.white.opacity(0.0), Color.white.opacity(0.8), Color.white.opacity(0.0)]),
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: lineWidth * 0.7, lineCap: .round)
                    )
                    .rotationEffect(glossRotation)
                    .blendMode(.screen)

                // Center value
                VStack(spacing: 4) {
                    Text("\(Int(clampedValue * 100))%")
                        .font(.system(size: size * 0.18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text("Loading")
                        .font(.system(size: size * 0.08, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            .onAppear {
                animatedValue = clampedValue
                withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
                    glossRotation = .degrees(360)
                }
            }
            .onChange(of: clampedValue) { newValue in
                animatedValue = newValue
            }
        }
    }
}

// MARK: - Превью

#Preview("Vertical") {
    GrabLoadingOverlay(progress: 0.2)
}

#Preview("Horizontal") {
    GrabLoadingOverlay(progress: 0.2)
        .previewInterfaceOrientation(.landscapeRight)
}
