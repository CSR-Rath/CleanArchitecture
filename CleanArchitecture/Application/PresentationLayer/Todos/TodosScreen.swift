import SwiftUI

struct TodosScreen: View {
    @ObservedObject private var viewModel: TodosViewModel

    init(viewModel: TodosViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        BaseView(
            title: "Todos",
            showBack: false,
            state: $viewModel.state,
            loadingAccessibilityIdentifier: "todos_loading_view"
        ) {
            todosContent
        }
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
