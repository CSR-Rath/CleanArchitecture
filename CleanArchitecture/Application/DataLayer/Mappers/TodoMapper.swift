import Foundation

enum TodoMapper {
    static func mapToDomain(_ dto: TodoDTO) -> Todo {
        Todo(
            id: dto.id,
            userId: dto.userId,
            title: dto.title,
            completed: dto.completed
        )
    }
}
