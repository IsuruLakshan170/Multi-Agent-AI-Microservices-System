package com.ai.microservices.orchestrator.service;

import com.ai.microservices.orchestrator.model.Task;
import com.ai.microservices.orchestrator.model.TaskRequest;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

@Service
public class TaskService {

    private final Map<String, Task> tasks = new ConcurrentHashMap<>();
    private final KafkaTemplate<String, Object> kafkaTemplate;

    public TaskService(KafkaTemplate<String, Object> kafkaTemplate) {
        this.kafkaTemplate = kafkaTemplate;
    }

    public Task createTask(TaskRequest request) {
        String taskId = UUID.randomUUID().toString();
        Task task = new Task(taskId, request.getDescription());

        // Determine required agents based on task description
        List<String> requiredAgents = determineRequiredAgents(request.getDescription());
        task.setRequiredAgents(requiredAgents);

        tasks.put(taskId, task);

        // Send task to agents via Kafka
        sendTaskToAgents(task);

        return task;
    }

    public Task getTask(String taskId) {
        return tasks.get(taskId);
    }

    public List<Task> getAllTasks() {
        return List.copyOf(tasks.values());
    }

    private List<String> determineRequiredAgents(String description) {
        // Simple logic - in real implementation, this could use AI to determine
        if (description.toLowerCase().contains("analyse") || description.toLowerCase().contains("plan")) {
            return List.of("llm-agent", "ml-agent");
        } else if (description.toLowerCase().contains("predict") || description.toLowerCase().contains("classify")) {
            return List.of("ml-agent");
        } else {
            return List.of("llm-agent");
        }
    }

    private void sendTaskToAgents(Task task) {
        task.setStatus(Task.TaskStatus.RUNNING);

        for (String agent : task.getRequiredAgents()) {
            String topic = "task." + agent + ".request";
            kafkaTemplate.send(topic, task.getId(), task);
        }
    }

    // Method to handle responses from agents
    public void handleAgentResponse(String taskId, String agentType, Object result) {
        Task task = tasks.get(taskId);
        if (task != null) {
            task.getResults().put(agentType, result);

            // Check if all agents have responded
            if (task.getResults().size() == task.getRequiredAgents().size()) {
                task.setStatus(Task.TaskStatus.AGGREGATING);
                aggregateResults(task);
            }
        }
    }

    private void aggregateResults(Task task) {
        // Simple aggregation - combine all results
        StringBuilder finalResult = new StringBuilder();
        finalResult.append("Task Results:\n");

        for (Map.Entry<String, Object> entry : task.getResults().entrySet()) {
            finalResult.append(entry.getKey()).append(": ").append(entry.getValue()).append("\n");
        }

        task.setFinalResult(finalResult.toString());
        task.setStatus(Task.TaskStatus.COMPLETED);
    }
}