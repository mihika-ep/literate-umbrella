"""
ML Service for Flight Delay Prediction
This service loads the trained model and provides predictions via HTTP
"""
from flask import Flask, request, jsonify
import joblib
import numpy as np
import pandas as pd
import json
import os

app = Flask(__name__)

# Load the model and airports data
MODEL_PATH = '../data/flight_delay_model.joblib'
AIRPORTS_PATH = '../data/airports.json'

model = None
airports = None

def load_model():
    global model, airports
    try:
        # Load the trained model
        model = joblib.load(MODEL_PATH)
        print(f"✓ Model loaded successfully from {MODEL_PATH}")
        
        # Load airports data
        with open(AIRPORTS_PATH, 'r') as f:
            airports = json.load(f)
        print(f"✓ Airports data loaded: {len(airports)} airports")
        
    except Exception as e:
        print(f"✗ Error loading model or data: {e}")
        raise

@app.route('/health', methods=['GET'])
def health():
    """Health check endpoint"""
    return jsonify({
        'status': 'healthy',
        'model_loaded': model is not None,
        'airports_loaded': airports is not None
    })

@app.route('/predict', methods=['POST'])
def predict():
    """
    Predict flight delay probability
    Expected JSON body:
    {
        "dayOfWeek": 1,
        "airportId": "12478"
    }
    
    Model expects 6 features: OriginAirportID, DestAirportID, Year, Month, DayofMonth, DayOfWeek
    We'll use the destination airport and set reasonable defaults for other values
    """
    try:
        data = request.get_json()
        
        if not data:
            return jsonify({'error': 'No data provided'}), 400
        
        day_of_week = data.get('dayOfWeek')
        airport_id = data.get('airportId')
        
        if day_of_week is None or airport_id is None:
            return jsonify({'error': 'Missing dayOfWeek or airportId'}), 400
        
        # Validate airport exists
        if str(airport_id) not in airports:
            return jsonify({'error': f'Unknown airport ID: {airport_id}'}), 400
        
        # Create feature array for prediction
        # Features: OriginAirportID, DestAirportID, Year, Month, DayofMonth, DayOfWeek
        # We'll use a common origin airport (10397 - Atlanta) and the requested destination
        # Use current year defaults for Year, Month, DayofMonth
        features_dict = {
            'OriginAirportID': [10397],           # Atlanta - major hub
            'DestAirportID': [int(airport_id)],   # Requested airport
            'Year': [2025],                        # Current year
            'Month': [11],                         # November
            'DayofMonth': [15],                    # Mid-month
            'DayOfWeek': [int(day_of_week)]       # 0-6
        }
        features = pd.DataFrame(features_dict)
        
        # Get prediction
        prediction = model.predict(features)[0]
        
        # Get prediction probability (confidence)
        if hasattr(model, 'predict_proba'):
            proba = model.predict_proba(features)[0]
            confidence = float(max(proba))
            delay_probability = float(proba[1]) if len(proba) > 1 else float(prediction)
        else:
            # For regression models or models without predict_proba
            delay_probability = float(prediction)
            confidence = 0.85  # Default confidence if not available
        
        return jsonify({
            'delayProbability': delay_probability,
            'confidence': confidence,
            'airportName': airports[str(airport_id)],
            'dayOfWeek': day_of_week
        })
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500

@app.route('/airports', methods=['GET'])
def get_airports():
    """Get all airports"""
    try:
        # Convert to list format for easier consumption
        airports_list = [
            {'id': aid, 'name': name} 
            for aid, name in sorted(airports.items(), key=lambda x: x[1])
        ]
        return jsonify(airports_list)
    except Exception as e:
        return jsonify({'error': str(e)}), 500

if __name__ == '__main__':
    load_model()
    # Run on port 5000 (different from Java Spring Boot on 8080)
    app.run(host='0.0.0.0', port=5000, debug=True)
