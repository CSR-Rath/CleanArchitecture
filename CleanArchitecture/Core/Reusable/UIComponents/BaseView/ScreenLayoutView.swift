//
//  ScreenLayout.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 12/9/26.
//

import SwiftUI

struct ScreenLayoutView<Header: View, Content: View, Footer: View>: View {
    
    private let isScrollable: Bool
    private let showsIndicators: Bool
    private let contentHorizontalPadding: CGFloat
    private let pinHeader: Bool
    private let onRefresh: (() async -> Void)?
    
    @ViewBuilder private let headerView: () -> Header
    @ViewBuilder private let contentView: () -> Content
    @ViewBuilder private let footerView: () -> Footer
    
    init(
        isScrollable: Bool = true,
        showsIndicators: Bool = false,
        contentHorizontalPadding: CGFloat = 16,
        pinHeader: Bool = false,
        onRefresh: (() async -> Void)? = nil,
        @ViewBuilder header: @escaping () -> Header = { EmptyView() },
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder footer: @escaping () -> Footer = { EmptyView() }
    ) {
        self.isScrollable = isScrollable
        self.showsIndicators = showsIndicators
        self.contentHorizontalPadding = contentHorizontalPadding
        self.pinHeader = pinHeader
        self.onRefresh = onRefresh
        self.headerView = header
        self.contentView = content
        self.footerView = footer
    }
    
    var body: some View {
        Group {
            if pinHeader {
                mainBody
                    .safeAreaInset(edge: .top, spacing: 0) {
                        headerView()
                    }
            } else {
                mainBody
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            footerView()
        }
    }
    @ViewBuilder
    private var mainBody: some View {
        if isScrollable {
            if let onRefresh {
                scrollContainer
                    .refreshable {
                        await onRefresh()
                    }
            } else {
                scrollContainer
            }
        } else {
            VStack(spacing: 0) {
                if !pinHeader { headerView() }
                contentView()
                    .padding(.horizontal, contentHorizontalPadding)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
    }
    
    private var scrollContainer: some View {
        ScrollView(showsIndicators: showsIndicators) {
            VStack(spacing: 0) {
                if !pinHeader {
                    headerView()
                }
                contentView()
                    .padding(.horizontal, contentHorizontalPadding)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
            }
        }
    }
}
