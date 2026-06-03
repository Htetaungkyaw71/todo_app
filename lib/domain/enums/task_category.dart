enum TaskCategory {
  todo,
  work,
  study,
  personal,
  health;

  static TaskCategory fromName(String value) {
    return TaskCategory.values.firstWhere(
      (category) => category.name == value,
      orElse: () => TaskCategory.todo,
    );
  }
}
