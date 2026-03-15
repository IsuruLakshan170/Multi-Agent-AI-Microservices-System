package com.ai.microservices.orchestrator.consumer;

import com.ai.microservices.orchestrator.model.Task;
import com.ai.microservices.orchestrator.service.TaskService;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

@Component
public class KafkaConsumer {

    private final TaskService taskService;

    public KafkaConsumer(TaskService taskService) {
        this.taskService = taskService;
    }

    @KafkaListener(topics = "task.llm-agent.response", groupId = "orchestrator-group")
    public void handleLlmAgentResponse(Task task) {
        taskService.handleAgentResponse(task.getId(), "llm-agent", task.getFinalResult());
    }

    @KafkaListener(topics = "task.ml-agent.response", groupId = "orchestrator-group")
    public void handleMlAgentResponse(Task task) {
        taskService.handleAgentResponse(task.getId(), "ml-agent", task.getFinalResult());
    }
}