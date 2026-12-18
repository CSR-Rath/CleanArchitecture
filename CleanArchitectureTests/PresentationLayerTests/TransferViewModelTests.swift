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

        guard case .info(let message, _, let doneButton) = viewModel.state else {
            XCTFail("Expected a demo-only confirmation")
            return
        }
        XCTAssertEqual(message, "Demo only. No money was moved.")
        XCTAssertEqual(doneButton.title, "Done")
    }
}
