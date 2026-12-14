
package com.example.taskapi;

import jakarta.persistence.*;

@Entity
@Table(name = "projects")
public class Project {
  @Id @GeneratedValue(strategy = GenerationType.IDENTITY) public Long id;
  public String name;
  @OneToMany (mappedBy = "project") public java.util.List<Task> tasks;
}

