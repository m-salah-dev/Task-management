import 'package:flutter/material.dart';

import 'package:user_directory/models/user_model.dart';
import 'package:user_directory/screens/details_screen.dart';
import 'package:user_directory/services/api_service.dart';

import 'package:user_directory/theem/color.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int currentIndex = 0;
  late final TaskManagementService taskService;
  late Future<List<UserItem>> usersFuture;
  List<UserItem> users = [];
  UserItem? selectedUser;

  final TextEditingController taskController = TextEditingController();
  final TextEditingController userNameController = TextEditingController();
  final TextEditingController userEmailController = TextEditingController();
  final TextEditingController userPhoneController = TextEditingController();
  final TextEditingController userCityController = TextEditingController();
  final TextEditingController userWebsiteController = TextEditingController();

  String _searchText = '';
  String _userFilter = 'all';

  @override
  void initState() {
    super.initState();
    taskService = TaskManagementService();
    usersFuture = taskService.fetchUsers();
  }

  void _showAddUserDialog() {
    userNameController.clear();
    userEmailController.clear();
    userPhoneController.clear();
    userCityController.clear();
    userWebsiteController.clear();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add New User'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: userNameController,
                decoration: const InputDecoration(
                  labelText: 'User Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: userEmailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: userPhoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: userCityController,
                decoration: const InputDecoration(
                  labelText: 'City',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: userWebsiteController,
                decoration: const InputDecoration(
                  labelText: 'Website',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = userNameController.text.trim();
              if (name.isEmpty) return;

              final newUser = UserItem(
                id: DateTime.now().millisecondsSinceEpoch,
                name: name,
                email: userEmailController.text.trim().isEmpty
                    ? 'no-email@example.com'
                    : userEmailController.text.trim(),
                city: userCityController.text.trim().isEmpty
                    ? 'Not specified'
                    : userCityController.text.trim(),
                phone: userPhoneController.text.trim().isEmpty
                    ? 'Not specified'
                    : userPhoneController.text.trim(),
                website: userWebsiteController.text.trim().isEmpty
                    ? 'no-website.com'
                    : userWebsiteController.text.trim(),
                isLocal: true,
              );

              setState(() {
                users.insert(0, newUser);
                selectedUser = newUser;
              });

              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteUser(UserItem user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete User'),
        content: Text(
          'Are you sure you want to delete ${user.name}? This will also delete all tasks assigned to this user.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                users.removeWhere((u) => u.id == user.id);
                taskService.deleteTasksByUserId(user.id);
                if (selectedUser?.id == user.id) {
                  selectedUser = users.isNotEmpty ? users.first : null;
                }
              });
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _addTask() {
    final title = taskController.text.trim();
    if (title.isEmpty || selectedUser == null) return;

    setState(() {
      taskService.addTask(title, selectedUser!);
      taskController.clear();
    });
  }

  void _openUserDetails(UserItem user) {
    final userTasks = taskService.tasks
        .where((t) => t.userId == user.id)
        .toList();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserDetailsPage(user: user, tasks: userTasks),
      ),
    );
  }

  Widget _buildUsersTab() {
    return FutureBuilder<List<UserItem>>(
      future: usersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 56,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Failed to load users',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        usersFuture = taskService.fetchUsers();
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasData) {
          final apiUsers = snapshot.data ?? [];
          final allUsers = [...users.where((u) => u.isLocal), ...apiUsers];

          if (selectedUser == null && allUsers.isNotEmpty) {
            selectedUser = allUsers.first;
          }

          final filteredUsers = allUsers.where((user) {
            final matchesSearch =
                user.name.toLowerCase().contains(_searchText) ||
                user.email.toLowerCase().contains(_searchText) ||
                user.city.toLowerCase().contains(_searchText);

            final matchesFilter = _userFilter == 'all'
                ? true
                : _userFilter == 'local'
                ? user.isLocal
                : !user.isLocal;

            return matchesSearch && matchesFilter;
          }).toList();

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                usersFuture = taskService.fetchUsers();
              });
              await usersFuture;
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  elevation: 4,
                  shadowColor: AppColors.primary.withValues(alpha: 0.12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: AppColors.primary,
                              child: const Icon(
                                Icons.groups_rounded,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Users',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text('Search users or open details directly'),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _MiniStat(
                                title: 'Total',
                                value: allUsers.length.toString(),
                                icon: Icons.person_rounded,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _MiniStat(
                                title: 'Local',
                                value: allUsers
                                    .where((u) => u.isLocal)
                                    .length
                                    .toString(),
                                icon: Icons.person_add_alt_1_rounded,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _showAddUserDialog,
                            icon: const Icon(Icons.person_add_rounded),
                            label: const Text('Add New User'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by user name or email',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: AppColors.tertiary.withValues(alpha: 0.16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) =>
                      setState(() => _searchText = value.trim().toLowerCase()),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _userFilter == 'all',
                      onSelected: (_) => setState(() => _userFilter = 'all'),
                    ),
                    ChoiceChip(
                      label: const Text('Local'),
                      selected: _userFilter == 'local',
                      onSelected: (_) => setState(() => _userFilter = 'local'),
                    ),
                    ChoiceChip(
                      label: const Text('API'),
                      selected: _userFilter == 'api',
                      onSelected: (_) => setState(() => _userFilter = 'api'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...filteredUsers.map(
                  (user) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      leading: Hero(
                        tag: 'user-avatar-${user.id}',
                        child: CircleAvatar(
                          radius: 24,
                          backgroundColor: user.isLocal
                              ? AppColors.secondary
                              : AppColors.primary,
                          child: Text(
                            user.name.isNotEmpty ? user.name[0] : '?',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              user.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (user.isLocal)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.secondary.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'Local',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.secondary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      subtitle: Text(
                        '${user.email}\n${user.city}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        onSelected: (value) {
                          if (value == 'details') {
                            _openUserDetails(user);
                          } else if (value == 'delete') {
                            _confirmDeleteUser(user);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'details',
                            child: Text('View Details'),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete User'),
                          ),
                        ],
                      ),
                      onTap: () => _openUserDetails(user),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildTasksTab() {
    final tasks = taskService.tasks;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.tertiary.withValues(alpha: 0.18), Colors.white],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 4,
            color: Colors.white,
            shadowColor: AppColors.primary.withValues(alpha: 0.12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(26),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Task Management',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Add a new task and assign it to the appropriate user',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _MiniStat(
                          title: 'Total',
                          value: taskService.totalCount.toString(),
                          icon: Icons.list_alt_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MiniStat(
                          title: 'Completed',
                          value: taskService.doneCount.toString(),
                          icon: Icons.check_circle_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: taskController,
                    decoration: InputDecoration(
                      labelText: 'New Task',
                      prefixIcon: const Icon(Icons.edit_note_rounded),
                      filled: true,
                      fillColor: AppColors.tertiary.withValues(alpha: 0.16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<UserItem>(
                    initialValue: selectedUser,
                    decoration: InputDecoration(
                      labelText: 'Select User',
                      prefixIcon: const Icon(Icons.person_rounded),
                      filled: true,
                      fillColor: AppColors.tertiary.withValues(alpha: 0.16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items:
                        [
                          ...users.where((u) => u.isLocal),
                          ...(taskService.tasks.isNotEmpty ? [] : []),
                        ].map((user) {
                          return DropdownMenuItem<UserItem>(
                            value: user,
                            child: Text(user.name),
                          );
                        }).toList(),
                    onChanged: (value) => setState(() => selectedUser = value),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _addTask,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add Task'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Current Tasks',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (tasks.isEmpty)
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.task_alt_rounded,
                      size: 54,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No tasks yet',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...tasks.asMap().entries.map((entry) {
              final index = entry.key;
              final task = entry.value;
              final isDone = task.done;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 2,
                color: isDone
                    ? AppColors.primary.withValues(alpha: 0.05)
                    : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(
                    color: isDone
                        ? AppColors.primary.withValues(alpha: 0.25)
                        : Colors.grey.withValues(alpha: 0.15),
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: isDone
                        ? AppColors.primary.withValues(alpha: 0.15)
                        : AppColors.tertiary.withValues(alpha: 0.35),
                    child: Icon(
                      isDone
                          ? Icons.check_rounded
                          : Icons.pending_actions_rounded,
                      color: isDone ? AppColors.dark : AppColors.secondary,
                    ),
                  ),
                  title: Text(
                    task.title,
                    style: TextStyle(
                      decoration: isDone ? TextDecoration.lineThrough : null,
                      fontWeight: FontWeight.w700,
                      color: isDone ? Colors.grey.shade600 : Colors.black87,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Assigned to: ${task.userName}',
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ),
                  trailing: PopupMenuButton<String>(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    onSelected: (value) {
                      if (value == 'toggle') {
                        setState(() => taskService.toggleTask(index));
                      } else if (value == 'delete') {
                        setState(() => taskService.deleteTask(index));
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'toggle',
                        child: Text('Toggle Status'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete Task'),
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  @override
  void dispose() {
    taskController.dispose();
    userNameController.dispose();
    userEmailController.dispose();
    userPhoneController.dispose();
    userCityController.dispose();
    userWebsiteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_buildUsersTab(), _buildTasksTab()];
    return Scaffold(
      appBar: AppBar(
        title: Text(currentIndex == 0 ? 'Users' : 'Task Management'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1),
            onPressed: _showAddUserDialog,
          ),
        ],
      ),
      body: pages[currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) => setState(() => currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.people_alt_rounded),
            label: 'Users',
          ),
          NavigationDestination(
            icon: Icon(Icons.task_alt_rounded),
            label: 'Tasks',
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _MiniStat({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) => Card(
    elevation: 1,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      child: Column(
        children: [
          Icon(icon, color: AppColors.secondary),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(title),
        ],
      ),
    ),
  );
}
