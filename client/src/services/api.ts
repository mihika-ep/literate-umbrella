/**
 * Flight Delay API Service
 * Handles all HTTP requests to the Spring Boot backend API
 * Provides methods to fetch airports and predict flight delays
 */

import axios from 'axios';
import type { Airport, DelayPrediction } from '../types';

const API_BASE_URL = '/api';

export const flightDelayApi = {
  /**
   * Fetch all airports sorted alphabetically
   */
  async getAirports(): Promise<Airport[]> {
    const response = await axios.get<Airport[]>(`${API_BASE_URL}/airports`);
    return response.data;
  },

  /**
   * Predict flight delay probability for a given day and airport
   */
  async predictDelay(dayOfWeek: number, airportId: string): Promise<DelayPrediction> {
    const response = await axios.get<DelayPrediction>(
      `${API_BASE_URL}/predict`,
      {
        params: { dayOfWeek, airportId }
      }
    );
    return response.data;
  }
};
