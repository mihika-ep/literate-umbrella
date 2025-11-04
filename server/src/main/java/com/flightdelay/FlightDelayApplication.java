package com.flightdelay;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Flight Delay Prediction API
 * This Spring Boot application exposes endpoints to:
 * - Predict flight delay probability based on day of week and airport
 * - Provide a list of all airports with their IDs
 * Uses the machine learning model created from FAA flight data
 */
@SpringBootApplication
public class FlightDelayApplication {
    public static void main(String[] args) {
        SpringApplication.run(FlightDelayApplication.class, args);
    }
}
