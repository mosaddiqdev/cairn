enum TaskStatus {
  pending('Pending'),
  done('Done'),
  partial('Partial'),
  missed('Missed');

  const TaskStatus(this.label);

  final String label;
}
