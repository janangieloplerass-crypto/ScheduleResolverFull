import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/ai_schedule_service.dart';
import '../providers/schedule_provider.dart';
import '../models/task_model.dart';
import 'task_input_screen.dart';
import 'recommendation_screen.dart';

class DashboardScreen extends StatelessWidget{
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheduleProvider = Provider.of<ScheduleProvider>(context);
    final aiService = Provider.of<AiScheduleService>(context);

    final sortedTasks = List<TaskModel>.from(scheduleProvider.tasks);
    sortedTasks.sort((a, b) => a.startTime.hour.compareTo(b.startTime.hour));

    return Scaffold(
      appBar: AppBar(
          title: const Text('Schedule Resolver'), centerTitle: true),
      body: Padding(padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // You can optionally keep this card as a fallback, but the button below will now auto-navigate!
            if (aiService.currentAnalysis != null && !aiService.isLoading)
              Card(
                color: Colors.green.shade100,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text('Recommendation Ready!!', style: TextStyle(fontWeight: FontWeight.bold)),
                      ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) =>
                      const RecommendationScreen())), child: const Text('View Recommendation'))
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 16),
            Expanded(
              child: sortedTasks.isEmpty
                  ? const Center(child: Text('No Task!'))
                  : ListView.builder(
                itemCount: sortedTasks.length,
                itemBuilder: (context, index) {
                  final task = sortedTasks[index];
                  return Card(
                    child: ListTile(
                      title: Text(task.title),
                      subtitle: Text("${task.category} | ${task.startTime.hour} : ${task.startTime.minute.toString().padLeft(2, '0')}"),
                      trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => scheduleProvider.removeTask(task.id)),
                    ),
                  );
                },
              ),
            ),

            if (sortedTasks.isNotEmpty)
              ElevatedButton(
                  onPressed: aiService.isLoading ? null : () async {
                    // 1. Wait for the AI Service to finish analyzing
                    await aiService.analyzeSchedule(scheduleProvider.tasks);

                    // 2. Ensure the widget is still on screen before navigating
                    if (!context.mounted) return;

                    // 3. Navigate if successful, or show an error
                    if (aiService.currentAnalysis != null) {
                      Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RecommendationScreen())
                      );
                    } else if (aiService.errorMessage != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(aiService.errorMessage!))
                      );
                    } else {
                      // This catches the silent return if the API key is empty
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Failed: Please ensure your Gemini API Key is added to AiScheduleService.'))
                      );
                    }
                  },
                  child: aiService.isLoading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Resolve Conflicts with AI')
              ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TaskInputScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}