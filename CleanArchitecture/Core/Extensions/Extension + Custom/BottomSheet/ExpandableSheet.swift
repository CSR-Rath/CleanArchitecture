import SwiftUI

/// A sheet that snaps between half height and true full screen.
struct ExpandableSheet<Content: View>: View {

    let isOpen: Bool
    let backgroundColor: Color
    let dismissible: Bool
    let showsCloseButton: Bool
    let showsDragIndicator: Bool
    let close: () -> Void
    let didClose: () -> Void
    let content: () -> Content

    @State private var isShown = false
    @State private var isExpanded = false
    @GestureState(resetTransaction: Transaction(animation: .easeOut(duration: 0.25)))
    private var drag: CGFloat = 0

    var body: some View {
        GeometryReader { proxy in
            let topInset = proxy.safeAreaInsets.top
            let full = proxy.size.height + topInset + proxy.safeAreaInsets.bottom
            let half = full * 0.5
            let proposed = (isExpanded ? full : half) - drag
            let height = min(max(proposed, half), full)
            let pulledDown = dismissible ? max(half - proposed, 0) : 0
            // 1 at half height, 0 at full screen, so the gap closes as you drag up
            let floating = (full - height) / (full - half)
            let inset = 8 * floating
            
            let screenRadius = screenCornerRadius(for: proxy.safeAreaInsets)
            // Concentric with the screen; square screens keep the old behaviour
            let bottomRadius = screenRadius > 0 ? screenRadius - inset : 34 * floating

            ZStack(alignment: .bottom) {
                Color.black
                    .opacity(isShown ? 0.3 : 0)
                    .onTapGesture {
                        if dismissible { close() }
                    }

                VStack(spacing: 0) {
                    header
                        .padding(.top, isExpanded ? topInset : 0)

                    content()
                        .frame(maxWidth: .infinity)
                }
                .frame(maxWidth: .infinity)
                .frame(height: height, alignment: .top)
                .background(backgroundColor)
//                .clipShape(RoundedRectangle(cornerRadius: 34 * floating, style: .continuous))
                .clipShape(
                    UnevenRoundedRectangle(
                        cornerRadii: .init(
                            topLeading: 34 * floating,
                            bottomLeading: bottomRadius,
                            bottomTrailing: bottomRadius,
                            topTrailing: 34 * floating
                        ),
                        style: .continuous
                    )
                )
                .contentShape(Rectangle())
                .gesture(dragGesture)
                .padding([.horizontal, .bottom], inset)
                .offset(y: isShown ? pulledDown : full)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea()
        }
        .modifier(ClearCoverBackground())
        .onAppear {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                isShown = true
            }
        }
        .onChange(of: isOpen) { open in
            withAnimation(.easeInOut(duration: 0.22)) {
                isShown = open
            }
            guard !open else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
                didClose()
            }
        }
    }

    private var header: some View {
        ZStack(alignment: .top) {
            if showsDragIndicator {
                Capsule()
                    .fill(Color.gray.opacity(0.4))
                    .frame(width: 40, height: 5)
                    .padding(.top, 8)
            }

            if showsCloseButton {
                HStack {
                    Spacer()
                    Button(action: close) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.black)
                            .frame(width: 32, height: 32)
                            .background(Color.gray.opacity(0.15))
                            .clipShape(Circle())
                    }
                }
                .padding([.horizontal, .top])
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 50, alignment: .top)
    }

    private var dragGesture: some Gesture {
        DragGesture(coordinateSpace: .global)
            .updating($drag) { value, state, _ in
                state = value.translation.height
            }
            .onEnded { value in
                let translation = value.translation.height

                if !isExpanded && translation > 180 && dismissible {
                    close()
                    return
                }

                withAnimation(.easeOut(duration: 0.25)) {
                    if translation < -50 {
                        isExpanded = true
                    } else if translation > 50 {
                        isExpanded = false
                    }
                }
            }
    }
    
    
    /// Estimated from the safe area, as there is no public API for the display radius.
    private func screenCornerRadius(for insets: EdgeInsets) -> CGFloat {
        // No home indicator: square screen (e.g. iPhone SE)
        guard insets.bottom > 0 else { return 0 }

        // The notch / Dynamic Island inset moves to the side in landscape
        switch max(insets.top, insets.leading, insets.trailing) {
        case 62...: return 62   // 16 Pro, 17 series, Air
        case 59...: return 55   // 14 Pro, 15, 16
        case 47...: return 47   // 12–14 (Pro Max / Plus are about 53)
        case 44...: return 39   // X, XS, 11 Pro
        default: return 0       // iPad and others
        }
    }
}

private struct ClearCoverBackground: ViewModifier {

    func body(content: Content) -> some View {
        if #available(iOS 16.4, *) {
            content.presentationBackground(.clear)
        } else {
            content.background(ClearBackgroundView())
        }
    }
}

/// iOS 16.0–16.3 has no API for a transparent cover.
private struct ClearBackgroundView: UIViewRepresentable {

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        DispatchQueue.main.async {
            view.superview?.superview?.backgroundColor = .clear
        }
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}
