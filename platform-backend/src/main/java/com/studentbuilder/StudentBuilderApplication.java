package com.studentbuilder;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Entry point for the Student App Builder platform backend.
 * Starts the Spring Boot REST API on port 8080.
 */
@SpringBootApplication
public class StudentBuilderApplication {

    public static void main(String[] args) {
        SpringApplication.run(StudentBuilderApplication.class, args);
    }
}
