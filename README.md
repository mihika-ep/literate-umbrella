# Flight Delay Hackathon
<!-- REPLACE THE TITLE WITH THE NAME OF THE EXERCISE -->

This repository includes a Copilot hackathon intended to give you practical experience using the tool.

## 🎯 Goal
<!-- ONE SENTENCE ABOUT THE GOAL OF THE EXERCISE -->
Build an application which will allow someone to select the day of the week and arrival airport to see the chance their flight will be delayed by more than 15 minutes.

## ✍️ Programming Languages
<!-- BULLETED LIST OF LANGUAGES INVOLVES -->
- TypeScript / JavaScript
- Python

## 💻 IDE
<!-- OPTIONALLY SPECIFY THE IDEs THAT SHOULD BE USED -->
- Visual Studio
- Visual Studio Code
- JetBrains IDEs

## 🗒️ Guide
<!-- STEP BY STEP INSTRUCTIONS DETAILING HOW TO COMPLETE THE EXERCISE -->
[GitHub Copilot](https://github.com/features/copilot) is your AI pair programmer, built to support you throughout your development experience. As with any new tool, using GitHub Copilot requires learning a few new skills. This project is built to do exactly that, to give you an opportunity to build a project, using the language and tools you typically use, with GitHub Copilot.

> **[Start hacking!](./hackathon.md)**

## Requirements

This project is configured with a [devcontainer](./.devcontainer/devcontainer.json), which can be [run locally](https://code.visualstudio.com/docs/devcontainers/containers) or in a [codespace](https://github.com/features/codespaces). Please refer to the [setup exercise](./content/0-get-started.md) for more information.

The project does assume you are familiar with programming, but is not prescriptive about language or framework choice.

## 🚀 Quick Start (Complete Application)

This repository now includes a fully implemented Flight Delay Predictor application with:

- **Backend**: Spring Boot REST API (Java 17 + Maven)
- **ML Service**: Python Flask microservice with scikit-learn
- **Frontend**: React + TypeScript + Vite

### Architecture

```
┌─────────────┐      ┌──────────────┐      ┌─────────────┐
│   React     │─────▶│  Spring Boot │─────▶│   Python    │
│  Frontend   │      │   REST API   │      │ ML Service  │
│  Port 3000  │      │   Port 8080  │      │  Port 5000  │
└─────────────┘      └──────────────┘      └─────────────┘
```

### Prerequisites

Install the following if not already available:

```bash
# Alpine Linux (in dev container)
sudo apk add openjdk17 maven python3 py3-pip nodejs npm

# Python dependencies
pip3 install flask pandas scikit-learn joblib

# Frontend dependencies (installed automatically by start script)
cd client && npm install
```

### Starting the Application

**Option 1: Start All Services Together** (Recommended)

```bash
./start_all.sh
```

This will start:
- Python ML Service on port 5000
- Spring Boot API on port 8080
- React Frontend on port 3000

Then open your browser to **http://localhost:3000**

**Option 2: Start Services Individually**

```bash
# 1. Start Python ML Service
cd server
python3 ml_service.py &

# 2. Start Spring Boot API
cd server
mvn clean package -DskipTests
java -jar target/flight-delay-api-1.0.0.jar &

# 3. Start React Frontend
cd client
npm install
npm run dev
```

### Stopping Services

```bash
./stop_services.sh
```

### API Endpoints

**Spring Boot REST API** (http://localhost:8080)

- `GET /api/airports` - Get list of all airports
- `GET /api/predict?dayOfWeek={1-7}&airportId={id}` - Get delay prediction

**Python ML Service** (http://localhost:5000)

- `GET /airports` - Get list of all airports (JSON)
- `POST /predict` - Get delay prediction
  ```json
  {
    "dayOfWeek": 1,
    "airportId": 12478
  }
  ```

### Project Structure

```
.
├── client/                    # React Frontend
│   ├── src/
│   │   ├── App.tsx           # Main component
│   │   ├── App.css           # Modern styling
│   │   ├── services/api.ts   # API client
│   │   └── types/index.ts    # TypeScript definitions
│   ├── vite.config.ts        # Vite configuration
│   └── package.json          # Frontend dependencies
│
├── server/                    # Spring Boot API
│   ├── src/main/java/com/flightdelay/
│   │   ├── FlightDelayApplication.java
│   │   ├── controller/FlightDelayController.java
│   │   ├── service/FlightDelayService.java
│   │   └── model/            # POJOs
│   ├── ml_service.py         # Python Flask ML service
│   ├── inspect_model.py      # Model inspection utility
│   ├── pom.xml               # Maven configuration
│   └── requirements.txt      # Python dependencies
│
├── data/
│   ├── airports.json         # 70 US airports
│   ├── flight_delay_model.joblib  # Trained ML model
│   └── flights.csv           # 2013 FAA data
│
├── start_all.sh              # Start all services
└── stop_services.sh          # Stop all services
```

### Testing the Application

1. **Frontend UI Test**: 
   - Open http://localhost:3000
   - Select a day of the week
   - Choose an airport
   - Click "Predict Delay"
   - View color-coded results (green/yellow/red)

2. **API Test**:
   ```bash
   # Get airports
   curl http://localhost:8080/api/airports
   
   # Get prediction (Monday, JFK)
   curl "http://localhost:8080/api/predict?dayOfWeek=1&airportId=12478"
   ```

3. **Direct ML Service Test**:
   ```bash
   # Get airports
   curl http://localhost:5000/airports
   
   # Get prediction
   curl -X POST http://localhost:5000/predict \
     -H "Content-Type: application/json" \
     -d '{"dayOfWeek": 1, "airportId": 12478}'
   ```

### Features

✨ **Modern UI**
- Sleek gradient design with smooth animations
- Dark theme for reduced eye strain
- Fully responsive (mobile + desktop)
- Color-coded risk levels

🎯 **Accurate Predictions**
- Trained on 2013 FAA flight data
- scikit-learn LogisticRegression model
- 70 major US airports supported
- Probability + confidence scores

⚡ **Fast & Reliable**
- RESTful microservices architecture
- CORS-enabled for cross-origin requests
- Proper error handling and loading states
- Real-time predictions

### Troubleshooting

**Port conflicts:**
```bash
# Check what's using the ports
lsof -i :3000,5000,8080

# Kill specific processes
lsof -ti:3000 | xargs kill -9
```

**ML Service not loading model:**
- Ensure `data/flight_delay_model.joblib` exists
- Check Python dependencies are installed
- View logs: `tail -f /tmp/ml_service.log`

**Spring Boot compilation errors:**
```bash
cd server
mvn clean install -DskipTests
```

**Frontend build errors:**
```bash
cd client
rm -rf node_modules package-lock.json
npm install
```

### Model Information

The ML model (`data/flight_delay_model.joblib`) predicts flight delays based on:

- **OriginAirportID**: Departure airport (fixed to Atlanta - 10397)
- **DestAirportID**: Arrival airport (user selected)
- **Year**: 2025 (current)
- **Month**: 11 (November)
- **DayofMonth**: 15 (mid-month)
- **DayOfWeek**: 1-7 (Monday-Sunday, user selected)

The model outputs:
- **delayProbability**: Likelihood of delay > 15 minutes (0.0 to 1.0)
- **confidence**: Model confidence score (0.0 to 1.0)

### Technologies Used

**Backend:**
- Java 17
- Spring Boot 3.2.0
- Maven
- Jackson (JSON processing)

**ML Service:**
- Python 3.12
- Flask 3.1.2
- scikit-learn 1.7.2
- pandas 2.3.3
- joblib 1.5.2

**Frontend:**
- React 18.2.0
- TypeScript 5.3.0
- Vite 5.0.0
- Axios 1.6.0
- CSS3 with animations

### Development

For development work, see individual component READMEs:
- [Frontend README](./client/README.md)
- [Server README](./server/README.md)

## 🤝 Contributing
Contributions are warmly welcomed! ✨

To contribute to a public exercise, please refer to our contribution guidelines [here](https://github.com/ps-copilot-sandbox/.github/blob/main/.github/CONTRIBUTING.md).

To create a net new exercise, please use [this repository template](https://github.com/ps-copilot-sandbox/copilot-exercise-template).
