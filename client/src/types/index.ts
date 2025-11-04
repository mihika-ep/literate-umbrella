/**
 * Type definitions for Flight Delay Prediction API
 * Defines the structure of data returned from the Spring Boot backend
 */

export interface Airport {
  id: string;
  name: string;
}

export interface DelayPrediction {
  delayProbability: number;
  confidence: number;
}

export interface PredictionRequest {
  dayOfWeek: number;
  airportId: string;
}
