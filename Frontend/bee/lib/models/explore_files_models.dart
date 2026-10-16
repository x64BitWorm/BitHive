class ListTreeEntryDto {
  final String name;
  final int size;
  final bool isDir;
  final DateTime createdAt;
  final bool? exists;

  ListTreeEntryDto({required this.name, required this.size, required this.isDir, required this.createdAt, this.exists});
}
