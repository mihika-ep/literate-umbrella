# Flight Delay Prediction API

A Spring Boot REST API for predicting flight delays based on day of week and airport.

## Prerequisites

- Java 17 or higher
- Maven 3.6 or higher

## Building the Application

```bash
cd server
mvn clean install
```

## Running the Application

```bash
mvn spring-boot:run
```

The API will be available at `http://localhost:8080`

## API Endpoints

### Get All Airports

```
GET /api/airports
```

Returns a list of all airports sorted alphabetically by name.

**Response Example:**
```json
[
  {
    "id": "ATL",
    "name": "Atlanta Hartsfield-Jackson International Airport"
  },
  {
    "id": "JFK",
    "name": "John F. Kennedy International Airport"
  }
]
```

### Predict Flight Delay

```
GET /api/predict?dayOfWeek={dayOfWeek}&airportId={airportId}
```

Returns the probability of a flight delay and confidence level.

**Parameters:**
- `dayOfWeek` (int): Day of the week (0-6, where 0 is Monday)
- `airportId` (string): Airport ID (e.g., "JFK", "ATL")

**Response Example:**
```json
{
  "delayProbability": 0.35,
  "confidence": 0.92
}
```

## Note on ML Model Integration

The current implementation uses mock data for predictions. To integrate with the actual Python ML model (`../data/flight_delay_model.joblib`), you have several options:

1. **Python Microservice**: Create a separate Python service and call it via HTTP
2. **DJL (Deep Java Library)**: Use DJL to load scikit-learn models
3. **ONNX Runtime**: Export the model to ONNX format and use ONNX Runtime for Java
4. **ProcessBuilder**: Call a Python script directly from Java

## Project Structure

```
server/
├── pom.xml
├── src/
│   └── main/
│       ├── java/
│       │   └── com/
│       │       └── flightdelay/
│       │           ├── FlightDelayApplication.java
│       │           ├── controller/
│       │           │   └── FlightDelayController.java
│       │           ├── service/
│       │           │   └── FlightDelayService.java
│       │           └── model/
│       │               ├── Airport.java
│       │               └── DelayPrediction.java
│       └── resources/
│           └── application.properties
└── README.md
```
