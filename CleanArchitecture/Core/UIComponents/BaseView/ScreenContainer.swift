//
//  ScreenContainer.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 12/9/26.
//

import SwiftUI

struct ScreenContainer<Header: View, Content: View, Footer: View>: View {
    
    private let isScrollable: Bool
    private let showsIndicators: Bool
    private let contentHorizontalPadding: CGFloat
    private let pinHeader: Bool
    private let onRefresh: (() async -> Void)?
    
    private let headerView: (() -> Header)?
    private let contentView: () -> Content
    private let footerView: (() -> Footer)?
    
    // Not private, so the extension in the other file can call it
    init(
        isScrollable: Bool,
        showsIndicators: Bool,
        contentHorizontalPadding: CGFloat,
        pinHeader: Bool,
        onRefresh: (() async -> Void)?,
        headerView: (() -> Header)?,
        contentView: @escaping () -> Content,
        footerView: (() -> Footer)?
    ) {
        self.isScrollable = isScrollable
        self.showsIndicators = showsIndicators
        self.contentHorizontalPadding = contentHorizontalPadding
        self.pinHeader = pinHeader
        self.onRefresh = onRefresh
        self.headerView = headerView
        self.contentView = contentView
        self.footerView = footerView
    }
    
    var body: some View {
        Group {
            if pinHeader, let headerView {
                mainBody
                    .safeAreaInset(edge: .top, spacing: 0) { headerView() }
            } else {
                mainBody
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let footerView { footerView() }
        }
    }
    
    @ViewBuilder
    private var mainBody: some View {
        if !isScrollable {
            stack(maxHeight: .infinity)
        } else if let onRefresh {
            scrollContainer.refreshable { await onRefresh() }
        } else {
            scrollContainer
        }
    }
    
    private var scrollContainer: some View {
        ScrollView(showsIndicators: showsIndicators) {
            stack(maxHeight: nil)
        }
    }
    
    private func stack(maxHeight: CGFloat?) -> some View {
        VStack(spacing: 0) {
            if !pinHeader, let headerView { headerView() }
            contentView()
                .padding(.horizontal, contentHorizontalPadding)
                .frame(maxWidth: .infinity, maxHeight: maxHeight, alignment: .topLeading)
        }
    }
}

// MARK: - 1. Header + Content + Footer
extension ScreenContainer {
    init(
        isScrollable: Bool = true,
        showsIndicators: Bool = false,
        contentHorizontalPadding: CGFloat = 16,
        pinHeader: Bool = false,
        onRefresh: (() async -> Void)? = nil,
        @ViewBuilder header: @escaping () -> Header,
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder footer: @escaping () -> Footer
    ) {
        self.init(isScrollable: isScrollable, showsIndicators: showsIndicators,
                  contentHorizontalPadding: contentHorizontalPadding,
                  pinHeader: pinHeader, onRefresh: onRefresh,
                  headerView: header, contentView: content, footerView: footer)
    }
}

// MARK: - 2. Header + Content
extension ScreenContainer where Footer == EmptyView {
    init(
        isScrollable: Bool = true,
        showsIndicators: Bool = false,
        contentHorizontalPadding: CGFloat = 16,
        pinHeader: Bool = false,
        onRefresh: (() async -> Void)? = nil,
        @ViewBuilder header: @escaping () -> Header,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.init(isScrollable: isScrollable, showsIndicators: showsIndicators,
                  contentHorizontalPadding: contentHorizontalPadding,
                  pinHeader: pinHeader, onRefresh: onRefresh,
                  headerView: header, contentView: content, footerView: nil)
    }
}

// MARK: - 3. Content + Footer
extension ScreenContainer where Header == EmptyView {
    init(
        isScrollable: Bool = true,
        showsIndicators: Bool = false,
        contentHorizontalPadding: CGFloat = 16,
        onRefresh: (() async -> Void)? = nil,
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder footer: @escaping () -> Footer
    ) {
        self.init(isScrollable: isScrollable, showsIndicators: showsIndicators,
                  contentHorizontalPadding: contentHorizontalPadding,
                  pinHeader: false, onRefresh: onRefresh,
                  headerView: nil, contentView: content, footerView: footer)
    }
}

// MARK: - 4. Content only
extension ScreenContainer where Header == EmptyView, Footer == EmptyView {
    init(
        isScrollable: Bool = true,
        showsIndicators: Bool = false,
        contentHorizontalPadding: CGFloat = 16,
        onRefresh: (() async -> Void)? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.init(isScrollable: isScrollable, showsIndicators: showsIndicators,
                  contentHorizontalPadding: contentHorizontalPadding,
                  pinHeader: false, onRefresh: onRefresh,
                  headerView: nil, contentView: content, footerView: nil)
    }
}


struct ScreenLayoutDemoView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Content only") { contentOnly }
                NavigationLink("Header + Content") { headerContent }
                NavigationLink("Content + Footer") { contentFooter }
                NavigationLink("All, pinned header + refresh") { FullDemoView() }
            }
            .navigationTitle("ScreenLayout Demo")
        }
    }
    
    private var contentOnly: some View {
        ScreenContainer {
            DemoRows(count: 20)
        }
    }
    
    private var headerContent: some View {
        ScreenContainer {
            DemoBar(title: "Header (scrolls away)", color: .blue)
        } content: {
            DemoRows(count: 20)
        }
    }
    
    private var contentFooter: some View {
        ScreenContainer {
            DemoRows(count: 20)
        } footer: {
            DemoBar(title: "Footer (stays at bottom)", color: .green)
        }
    }
}

private struct FullDemoView: View {
    @State private var count = 10
    
    var body: some View {
        ScreenContainer(
            pinHeader: true,
            onRefresh: {
                try? await Task.sleep(for: .seconds(1))
                count += 5
            }
        ) {
            DemoBar(title: "Pinned Header", color: .blue)
        } content: {
            DemoRows(count: count)
        } footer: {
            DemoBar(title: "Total: \(count) rows", color: .green)
        }
    }
}

private struct DemoBar: View {
    let title: String
    let color: Color
    
    var body: some View {
        Text(title)
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(color)
    }
}

private struct DemoRows: View {
    let count: Int
    
    var body: some View {
        LazyVStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { index in
                Text("Row \(index + 1)")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color.gray.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    ScreenLayoutDemoView()
}
