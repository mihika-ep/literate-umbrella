package com.flightdelay.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.flightdelay.model.Airport;
import com.flightdelay.model.DelayPrediction;
import org.springframework.stereotype.Service;

import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class FlightDelayService {
    private static final String ML_SERVICE_URL = "http://localhost:5000";
    private final ObjectMapper objectMapper = new ObjectMapper();

    /**
     * Get list of all airports sorted alphabetically by name
     * Fetches from Python ML service
     */
    public List<Airport> getAirports() throws Exception {
        URL url = new URL(ML_SERVICE_URL + "/airports");
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("GET");
        conn.setRequestProperty("Content-Type", "application/json");
        
        int responseCode = conn.getResponseCode();
        if (responseCode == 200) {
            JsonNode response = objectMapper.readTree(conn.getInputStream());
            List<Airport> airports = new ArrayList<>();
            
            for (JsonNode node : response) {
                String id = node.get("id").asText();
                String name = node.get("name").asText();
                airports.add(new Airport(id, name));
            }
            
            return airports;
        } else {
            throw new Exception("Failed to fetch airports from ML service: " + responseCode);
        }
    }

    /**
     * Predict flight delay probability based on day of week and airport ID
     * Calls Python ML service which uses the actual trained model
     */
    public DelayPrediction predictDelay(int dayOfWeek, String airportId) throws Exception {
        URL url = new URL(ML_SERVICE_URL + "/predict");
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("POST");
        conn.setRequestProperty("Content-Type", "application/json");
        conn.setDoOutput(true);
        
        // Create request body
        Map<String, Object> requestBody = new HashMap<>();
        requestBody.put("dayOfWeek", dayOfWeek);
        requestBody.put("airportId", airportId);
        
        // Send request
        String jsonInputString = objectMapper.writeValueAsString(requestBody);
        try (OutputStream os = conn.getOutputStream()) {
            byte[] input = jsonInputString.getBytes(StandardCharsets.UTF_8);
            os.write(input, 0, input.length);
        }
        
        // Read response
        int responseCode = conn.getResponseCode();
        if (responseCode == 200) {
            JsonNode response = objectMapper.readTree(conn.getInputStream());
            double delayProbability = response.get("delayProbability").asDouble();
            double confidence = response.get("confidence").asDouble();
            
            return new DelayPrediction(delayProbability, confidence);
        } else {
            throw new Exception("Failed to get prediction from ML service: " + responseCode);
        }
    }
}
