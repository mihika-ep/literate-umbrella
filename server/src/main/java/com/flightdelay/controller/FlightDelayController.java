package com.flightdelay.controller;

import com.flightdelay.model.Airport;
import com.flightdelay.model.DelayPrediction;
import com.flightdelay.service.FlightDelayService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api")
@CrossOrigin(origins = "*")
public class FlightDelayController {

    @Autowired
    private FlightDelayService flightDelayService;

    /**
     * Get all airports sorted alphabetically
     * GET /api/airports
     */
    @GetMapping("/airports")
    public ResponseEntity<List<Airport>> getAirports() {
        try {
            List<Airport> airports = flightDelayService.getAirports();
            return ResponseEntity.ok(airports);
        } catch (Exception e) {
            return ResponseEntity.internalServerError().build();
        }
    }

    /**
     * Predict flight delay probability
     * GET /api/predict?dayOfWeek={dayOfWeek}&airportId={airportId}
     */
    @GetMapping("/predict")
    public ResponseEntity<DelayPrediction> predictDelay(
            @RequestParam("dayOfWeek") int dayOfWeek,
            @RequestParam("airportId") String airportId) {
        try {
            DelayPrediction prediction = flightDelayService.predictDelay(dayOfWeek, airportId);
            return ResponseEntity.ok(prediction);
        } catch (Exception e) {
            return ResponseEntity.internalServerError().build();
        }
    }
}
