import SwiftUI

// MARK: - Task Model
struct Task: Codable {
    let id: UUID
    var title: String
    var isCompleted: Bool
    let createdDate: Date
    
    init(title: String) {
        self.id = UUID()
        self.title = title
        self.isCompleted = false
        self.createdDate = Date()
    }
}

// MARK: - Task Manager
class TaskManager {
    static let shared = TaskManager()
    private let key = "SavedTasks"
    
    private init() {}
    
    func saveTasks(_ tasks: [Task]) {
        if let data = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
    
    func loadTasks() -> [Task] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let tasks = try? JSONDecoder().decode([Task].self, from: data) else {
            return []
        }
        return tasks
    }
}

// MARK: - ContentView (Main View)
struct ContentView: View {
    @State private var tasks: [Task] = []
    @State private var showingAddTask = false
    @State private var newTaskTitle = ""
    
    private let taskManager = TaskManager.shared
    
    var body: some View {
        NavigationView {
            List {
                ForEach(tasks, id: \.id) { task in
                    TaskRowView(task: task) {
                        toggleTask(task)
                    }
                }
                .onDelete(perform: deleteTask)
            }
            .navigationTitle("To-Do List")
            .toolbar {
                Button("Add") {
                    showingAddTask = true
                }
            }
            .alert("New Task", isPresented: $showingAddTask) {
                TextField("Task title", text: $newTaskTitle)
                Button("Add") { addTask() }
                Button("Cancel", role: .cancel) {}
            }
        }
        .onAppear { loadTasks() }
    }
    
    private func loadTasks() {
        tasks = taskManager.loadTasks()
    }
    
    private func addTask() {
        guard !newTaskTitle.isEmpty else { return }
        tasks.append(Task(title: newTaskTitle))
        taskManager.saveTasks(tasks)
        newTaskTitle = ""
    }
    
    private func toggleTask(_ task: Task) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index].isCompleted.toggle()
            taskManager.saveTasks(tasks)
        }
    }
    
    private func deleteTask(at offsets: IndexSet) {
        tasks.remove(atOffsets: offsets)
        taskManager.saveTasks(tasks)
    }
}

struct TaskRowView: View {
    let task: Task
    let onToggle: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onToggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(task.isCompleted ? .green : .gray)
            }
            .buttonStyle(PlainButtonStyle())
            
            Text(task.title)
                .strikethrough(task.isCompleted)
                .foregroundColor(task.isCompleted ? .gray : .primary)
            
            Spacer()
        }
        .onTapGesture { onToggle() }
    }
}
