/**
 * Flight Delay Prediction Application
 * Modern, elegant interface for predicting flight delays
 * Users select day of week and airport to get delay probability predictions
 */

import { useState, useEffect } from 'react';
import { flightDelayApi } from './services/api';
import type { Airport, DelayPrediction } from './types';
import './App.css';

const DAYS_OF_WEEK = [
  { id: 1, name: 'Monday' },
  { id: 2, name: 'Tuesday' },
  { id: 3, name: 'Wednesday' },
  { id: 4, name: 'Thursday' },
  { id: 5, name: 'Friday' },
  { id: 6, name: 'Saturday' },
  { id: 7, name: 'Sunday' }
];

function App() {
  const [airports, setAirports] = useState<Airport[]>([]);
  const [selectedDay, setSelectedDay] = useState<number>(1);
  const [selectedAirport, setSelectedAirport] = useState<string>('');
  const [prediction, setPrediction] = useState<DelayPrediction | null>(null);
  const [loading, setLoading] = useState<boolean>(false);
  const [error, setError] = useState<string>('');

  // Load airports on component mount
  useEffect(() => {
    loadAirports();
  }, []);

  const loadAirports = async () => {
    try {
      const data = await flightDelayApi.getAirports();
      setAirports(data);
      if (data.length > 0) {
        setSelectedAirport(data[0].id);
      }
    } catch (err) {
      setError('Failed to load airports. Please try again.');
      console.error('Error loading airports:', err);
    }
  };

  const handlePredict = async () => {
    if (!selectedAirport) {
      setError('Please select an airport');
      return;
    }

    setLoading(true);
    setError('');
    setPrediction(null);

    try {
      const result = await flightDelayApi.predictDelay(selectedDay, selectedAirport);
      setPrediction(result);
    } catch (err) {
      setError('Failed to get prediction. Please try again.');
      console.error('Error predicting delay:', err);
    } finally {
      setLoading(false);
    }
  };

  const getDelayRiskLevel = (probability: number): string => {
    if (probability < 0.2) return 'low';
    if (probability < 0.5) return 'medium';
    return 'high';
  };

  const selectedAirportName = airports.find(a => a.id === selectedAirport)?.name || '';
  const selectedDayName = DAYS_OF_WEEK.find(d => d.id === selectedDay)?.name || '';

  return (
    <div className="app">
      <div className="container">
        <header className="header">
          <div className="header-icon">✈️</div>
          <h1 className="header-title">Flight Delay Predictor</h1>
          <p className="header-subtitle">
            Predict the likelihood of flight delays based on historical FAA data
          </p>
        </header>

        <div className="card">
          <div className="form-group">
            <label className="form-label">
              <span className="label-icon">📅</span>
              Day of Week
            </label>
            <select
              className="form-select"
              value={selectedDay}
              onChange={(e) => setSelectedDay(Number(e.target.value))}
            >
              {DAYS_OF_WEEK.map((day) => (
                <option key={day.id} value={day.id}>
                  {day.name}
                </option>
              ))}
            </select>
          </div>

          <div className="form-group">
            <label className="form-label">
              <span className="label-icon">🛬</span>
              Arrival Airport
            </label>
            <select
              className="form-select"
              value={selectedAirport}
              onChange={(e) => setSelectedAirport(e.target.value)}
              disabled={airports.length === 0}
            >
              {airports.map((airport) => (
                <option key={airport.id} value={airport.id}>
                  {airport.name}
                </option>
              ))}
            </select>
          </div>

          <button
            className="predict-button"
            onClick={handlePredict}
            disabled={loading || !selectedAirport}
          >
            {loading ? (
              <>
                <span className="spinner"></span>
                Analyzing...
              </>
            ) : (
              <>
                <span className="button-icon">🔮</span>
                Predict Delay
              </>
            )}
          </button>

          {error && (
            <div className="error-message">
              <span className="error-icon">⚠️</span>
              {error}
            </div>
          )}
        </div>

        {prediction && (
          <div className="result-card">
            <div className="result-header">
              <h2 className="result-title">Prediction Results</h2>
              <p className="result-details">
                {selectedDayName} at {selectedAirportName}
              </p>
            </div>

            <div className="metrics-grid">
              <div className={`metric-card risk-${getDelayRiskLevel(prediction.delayProbability)}`}>
                <div className="metric-label">Delay Probability</div>
                <div className="metric-value">
                  {(prediction.delayProbability * 100).toFixed(1)}%
                </div>
                <div className="metric-description">
                  Chance of delay &gt; 15 minutes
                </div>
              </div>

              <div className="metric-card">
                <div className="metric-label">Model Confidence</div>
                <div className="metric-value">
                  {(prediction.confidence * 100).toFixed(1)}%
                </div>
                <div className="metric-description">
                  Prediction reliability score
                </div>
              </div>
            </div>

            <div className="risk-indicator">
              <div className="risk-label">Risk Level:</div>
              <div className={`risk-badge risk-${getDelayRiskLevel(prediction.delayProbability)}`}>
                {getDelayRiskLevel(prediction.delayProbability).toUpperCase()}
              </div>
            </div>
          </div>
        )}

        <footer className="footer">
          <p>Data based on 2013 FAA flight records</p>
        </footer>
      </div>
    </div>
  );
}

export default App;
