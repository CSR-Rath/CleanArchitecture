import SwiftUI

enum Fixed {
    case sheetTop
    case sheetHalf

    var height: CGFloat {
        let screenHeight = UIScreen.main.bounds.height

        switch self {
        case .sheetTop:
            return screenHeight
        case .sheetHalf:
            return screenHeight / 2
        }
    }
}

enum Fractions {
    case sheetHalfFull
    case sheetHalfTop

    var fractions: [CGFloat] {
        switch self {
        case .sheetHalfFull:
            return [0.5, 1.0]
        case .sheetHalfTop:
            return [0.5, 1.0]
        }
    }
}

enum SheetType {
    case fullScreen
    case fixed(Fixed)
    case fractions(Fractions)
    case present
    case auto

    var isFullScreen: Bool {
        if case .fullScreen = self { return true }
        return false
    }

    /// 50% to true full screen, drawn by ExpandableSheet
    var isExpandable: Bool {
        if case .fractions(.sheetHalfFull) = self { return true }
        return false
    }

    var isAuto: Bool {
        if case .auto = self { return true }
        return false
    }

    /// `autoHeight` is the measured content height, used only by `.auto`.
    func detents(autoHeight: CGFloat) -> Set<PresentationDetent> {
        switch self {
        case .fullScreen:
            return [.large]
        case .fixed(let fixed):
            return [.height(fixed.height)]
        case .fractions(let value):
            return Set(value.fractions.map { $0 >= 1 ? .large : .fraction($0) })
        case .present:
            return [.fraction(0.5)]
        case .auto:
            // .medium is a placeholder until the first measurement
            return autoHeight > 0 ? [.height(autoHeight)] : [.medium]
        }
    }
}
