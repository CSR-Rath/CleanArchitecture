//
//  GlassBackButton.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 12/23/26.
//


import SwiftUI

enum GlassButtonType {
    case back
    case close
}

struct GlassBackButton: View {
    @Environment(\.dismiss) private var dismiss

    var type: GlassButtonType = .back
    var size: CGFloat = 44
    var iconColor: Color = Color(white: 0.11)
    var action: (() -> Void)? = nil

    private var u: CGFloat { size / 44 }

    var body: some View {
        Button {
            if let action {
                action()
            } else {
                dismiss()
            }
        } label: {
            ZStack {
                Circle()
                    .fill(Color.clear)
                       .background {
                           BlurView(style: .light)
                               .clipShape(Circle())
                       }

                // Grey rim
                Circle().strokeBorder(
                    AngularGradient(stops: [
                        .init(color: Color(white: 0.76), location: 0),
                        .init(color: .white, location: 0.25),
                        .init(color: Color(white: 0.76), location: 0.5),
                        .init(color: .white, location: 0.75),
                        .init(color: Color(white: 0.76), location: 1)
                    ], center: .center),
                    lineWidth: 1.4 * u
                )

                // Inner highlight
                Circle()
                    .inset(by: 1.3 * u)
                    .strokeBorder(.white, lineWidth: 0.9 * u)
                    .blur(radius: 0.3 * u)

                // Icon
                switch type {
                case .back:
                    Chevron()
                        .stroke(
                            iconColor,
                            style: StrokeStyle(
                                lineWidth: 2.6 * u,
                                lineCap: .round,
                                lineJoin: .round
                            )
                        )
                        .frame(width: 6.2 * u, height: 12.5 * u)
                        .offset(x: -0.7 * u)

                case .close:
                    CloseIcon()
                        .stroke(
                            iconColor,
                            style: StrokeStyle(
                                lineWidth: 2.6 * u,
                                lineCap: .round,
                                lineJoin: .round
                            )
                        )
                        .frame(width: 12 * u, height: 12 * u)
                }
               
            }
            .frame(width: size, height: size)
            .contentShape(Circle())
        }
        .buttonStyle(PressScaleStyle())
        .accessibilityLabel(type == .back ? "Back" : "Close")
    }
}

private struct CloseIcon: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()

        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))

        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))

        return path
    }
}

private struct Chevron: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        return path
    }
}

private struct PressScaleStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 1.08 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6),
                       value: configuration.isPressed)
    }
}


struct DemoBackButton: View {
    var body: some View {
        ZStack {
            Color.primaryColor.ignoresSafeArea()
            VStack(spacing: 40) {
                GlassBackButton(type: .close, iconColor: .black)
                GlassBackButton(type: .back, iconColor: .black)
                GlassBackButton(iconColor: .white)
                GlassBackButton(type: .close, size: 100, iconColor: .black)
                GlassBackButton(type: .back, size: 100, iconColor: .white)
            }
        }
    }
}

import SwiftUI

struct BlurView: UIViewRepresentable {
    var style: UIBlurEffect.Style = .systemUltraThinMaterial

    func makeUIView(context: Context) -> UIVisualEffectView {
        UIVisualEffectView(effect: UIBlurEffect(style: style))
    }

    func updateUIView(
        _ uiView: UIVisualEffectView,
        context: Context
    ) {
        uiView.effect = UIBlurEffect(style: style)
    }
}

#Preview {
    DemoBackButton()
}
