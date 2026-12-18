import SwiftUI

struct TodosScreen: View {
    @ObservedObject private var viewModel: TodosViewModel

    init(viewModel: TodosViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .idle:
                todosContent
            case .loading, .shimmerLoading:
                ProgressView("Loading Todos...")
                    .accessibilityIdentifier("todos_loading_view")
            case .failed(let message):
                UIStateMessageView(
                    message: message,
                    leftButton: nil,
                    rightButton: ButtonInfo(title: "Retry") {
                        Task {
                            await viewModel.loadTodos()
                        }
                    },
                    rightButtonAccessibilityIdentifier: "todos_retry_button"
                )
            case .failedAction(let message, let leftButton, let rightButton),
                 .info(let message, let leftButton, let rightButton):
                UIStateMessageView(
                    message: message,
                    leftButton: leftButton,
                    rightButton: rightButton
                )
            }
        }
        .navigationTitle("Todos")
        .task {
            await viewModel.loadTodos()
        }
    }

    @ViewBuilder
    private var todosContent: some View {
        if viewModel.todos.isEmpty {
            VStack(spacing: 8) {
                Image(systemName: "checklist")
                    .font(.largeTitle)
                Text("No todos yet")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            List(viewModel.todos) { todo in
                HStack(spacing: 12) {
                    Image(systemName: todo.completed ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(todo.completed ? .green : .secondary)
                    Text(todo.title)
                        .font(.body)
                    Spacer(minLength: 0)
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("todos_item_\(todo.id)")
            }
            .accessibilityIdentifier("todos_list")
        }
    }
}
