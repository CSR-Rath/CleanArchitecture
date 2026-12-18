import XCTest
@testable import CleanArchitecture

@MainActor
final class TransferViewModelTests: XCTestCase {
    func testSubmitRejectsNonFiniteAmount() {
        let viewModel = TransferViewModel()
        viewModel.amount = String(Double.infinity)

        viewModel.submitTransfer()

        XCTAssertEqual(viewModel.state, .failed(message: "Please enter a valid transfer amount."))
    }

    func testConfirmedTransferIsClearlyMarkedAsDemo() {
        let viewModel = TransferViewModel()
        viewModel.amount = "25.50"
        viewModel.submitTransfer()

        guard case .info(_, _, let confirmButton) = viewModel.state else {
            XCTFail("Expected a confirmation prompt")
            return
        }

        confirmButton.action?()

        XCTAssertEqual(
            viewModel.state,
            .info(message: "Demo only. No money was moved.", rightBtn: ButtonInfo(title: "Done"))
        )
    }
}
