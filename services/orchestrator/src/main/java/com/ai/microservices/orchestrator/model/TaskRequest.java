package com.ai.microservices.orchestrator.model;

import jakarta.validation.constraints.NotBlank;
import java.util.List;

public class TaskRequest {

    @NotBlank(message = "Task description is required")
    private String description;

    private List<String> requiredAgents;

    // Constructors
    public TaskRequest() {}

    public TaskRequest(String description) {
        this.description = description;
    }

    public TaskRequest(String description, List<String> requiredAgents) {
        this.description = description;
        this.requiredAgents = requiredAgents;
    }

    // Getters and Setters
    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public List<String> getRequiredAgents() {
        return requiredAgents;
    }

    public void setRequiredAgents(List<String> requiredAgents) {
        this.requiredAgents = requiredAgents;
    }
}