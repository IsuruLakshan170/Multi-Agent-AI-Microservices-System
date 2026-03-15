package com.ai.microservices.orchestrator.model;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

public class Task {

    private String id;
    private String description;
    private TaskStatus status;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
    private List<String> requiredAgents;
    private Map<String, Object> results;
    private String finalResult;

    // Constructors
    public Task() {}

    public Task(String id, String description) {
        this.id = id;
        this.description = description;
        this.status = TaskStatus.QUEUED;
        this.createdAt = LocalDateTime.now();
        this.updatedAt = LocalDateTime.now();
    }

    // Getters and Setters
    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public TaskStatus getStatus() {
        return status;
    }

    public void setStatus(TaskStatus status) {
        this.status = status;
        this.updatedAt = LocalDateTime.now();
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public LocalDateTime getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(LocalDateTime updatedAt) {
        this.updatedAt = updatedAt;
    }

    public List<String> getRequiredAgents() {
        return requiredAgents;
    }

    public void setRequiredAgents(List<String> requiredAgents) {
        this.requiredAgents = requiredAgents;
    }

    public Map<String, Object> getResults() {
        return results;
    }

    public void setResults(Map<String, Object> results) {
        this.results = results;
    }

    public String getFinalResult() {
        return finalResult;
    }

    public void setFinalResult(String finalResult) {
        this.finalResult = finalResult;
    }

    public enum TaskStatus {
        QUEUED, RUNNING, AGGREGATING, COMPLETED, FAILED
    }
}