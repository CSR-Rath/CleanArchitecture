import SwiftUI

struct SheetModifier<SheetContent: View>: ViewModifier {

    @Binding private var isPresented: Bool

    private let sheetType: SheetType
    private let backgoundColor: Color
    private let dismissible: Bool
    private let isCloseButtonHidden: Bool
    private let isCapsuleHidden: Bool
    private let onDismissCompleted: (() -> Void)?
    private let builder: () -> SheetContent

    @State private var showsExpandable = false

    private var wantsExpandable: Bool {
        isPresented && sheetType.isExpandable
    }

    init(
        isPresented: Binding<Bool>,
        sheetType: SheetType,
        backgoundColor: Color,
        dismissible: Bool = true,
        isCloseButtonHidden: Bool = false,
        isCapsuleHidden: Bool = false,
        onDismissCompleted: (() -> Void)? = nil,
        @ViewBuilder builder: @escaping () -> SheetContent
    ) {
        self._isPresented = isPresented
        self.sheetType = sheetType
        self.backgoundColor = backgoundColor
        self.dismissible = dismissible
        self.isCloseButtonHidden = isCloseButtonHidden
        self.isCapsuleHidden = isCapsuleHidden
        self.onDismissCompleted = onDismissCompleted
        self.builder = builder
    }

    func body(content: Content) -> some View {
        content
            .sheet(isPresented: binding(fullScreen: false), onDismiss: onDismissCompleted) {
                container
            }
            /// full screen
            .fullScreenCover(isPresented: binding(fullScreen: true), onDismiss: onDismissCompleted) {
                container
            }
            .fullScreenCover(isPresented: $showsExpandable, onDismiss: onDismissCompleted) {
                ExpandableSheet(
                    isOpen: isPresented,
                    backgroundColor: backgoundColor,
                    dismissible: dismissible,
                    showsCloseButton: !isCloseButtonHidden,
                    showsDragIndicator: !isCapsuleHidden,
                    close: { isPresented = false },
                    didClose: {
                        if !isPresented { setExpandable(false) }
                    },
                    content: builder
                )
            }
            .onAppear {
                if wantsExpandable { setExpandable(true) }
            }
            .onChange(of: wantsExpandable) { wants in
                // Closing is handled by ExpandableSheet after its animation
                if wants { setExpandable(true) }
            }
    }

    // The sheet animates itself, so turn off the cover's own slide
    private func setExpandable(_ value: Bool) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            showsExpandable = value
        }
    }

    private func binding(fullScreen: Bool) -> Binding<Bool> {
        Binding(
            get: {
                isPresented && !sheetType.isExpandable && sheetType.isFullScreen == fullScreen
            },
            set: { if !$0 { isPresented = false } }
        )
    }

    private var container: some View {
        SheetContainer(
            sheetType: sheetType,
            backgroundColor: backgoundColor,
            dismissible: dismissible,
            // A full screen cover can't be swiped away, so it needs the button
            showsCloseButton: !isCloseButtonHidden || (sheetType.isFullScreen && dismissible),
            showsDragIndicator: !isCapsuleHidden,
            close: { isPresented = false },
            content: builder
        )
    }
}

private struct SheetContainer<Content: View>: View {

    let sheetType: SheetType
    let backgroundColor: Color
    let dismissible: Bool
    let showsCloseButton: Bool
    let showsDragIndicator: Bool
    let close: () -> Void
    let content: () -> Content

    @State private var contentHeight: CGFloat = 0

    var body: some View {
        layout
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(backgroundColor.ignoresSafeArea())
            .presentationDetents(sheetType.detents(autoHeight: contentHeight))
            .presentationDragIndicator(showsDragIndicator ? .visible : .hidden)
            .interactiveDismissDisabled(!dismissible)
//            .modifier(SheetCornerRadius(radius: 20))
    }

    @ViewBuilder
    private var layout: some View {
        if sheetType.isAuto {
            
            stack
                .fixedSize(horizontal: false, vertical: true)
                .background(
                    GeometryReader { proxy in
                        Color.clear
                            .onAppear { contentHeight = proxy.size.height }
                            .onChange(of: proxy.size.height) { contentHeight = $0 }
                    }
                )
            
        } else {
            stack
        }
    }

    private var stack: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                if showsCloseButton {
                    Button(action: close) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.black)
                            .frame(width: 32, height: 32)
                            .background(Color.gray.opacity(0.15))
                            .clipShape(Circle())
                    }
                }
            }
            .padding(.horizontal)
            .frame(height: showsCloseButton ? 56 : 24)

            content()
                .frame(maxWidth: .infinity)
        }
    }
}

private struct SheetCornerRadius: ViewModifier {

    let radius: CGFloat

    func body(content: Content) -> some View {
        if #available(iOS 16.4, *) {
            content.presentationCornerRadius(radius)
        } else {
            content
        }
    }
}
