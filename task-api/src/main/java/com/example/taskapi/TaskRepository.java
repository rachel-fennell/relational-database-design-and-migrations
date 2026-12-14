// TaskRepository.java
package com.example.taskapi;

import org.springframework.data.jpa.repository.JpaRepository;

public interface TaskRepository extends JpaRepository<Task, Long> { 
    java.util.List<Task> findByProjectId(long projectId);
}