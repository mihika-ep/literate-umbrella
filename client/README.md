# Flight Delay Predictor - Frontend

A modern, elegant React + TypeScript application for predicting flight delays based on historical FAA data.

## Features

✨ Modern, sleek gradient design with smooth animations  
📱 Fully responsive for mobile and desktop  
🎨 Color-coded risk levels (low/medium/high)  
⚡ Real-time predictions with loading states  
🎯 Clear, intuitive interface  
🌙 Dark theme for reduced eye strain  
💫 Smooth transitions and hover effects  

## Tech Stack

- **React 18** - UI library
- **TypeScript** - Type safety
- **Vite** - Build tool and dev server
- **Axios** - HTTP client
- **CSS3** - Modern styling with animations

## Prerequisites

- Node.js 18+ (or npm/yarn)
- Backend services running:
  - Spring Boot API on port 8080
  - Python ML Service on port 5000

## Installation

```bash
# Install dependencies
npm install
```

## Development

```bash
# Start development server
npm run dev
```

The application will be available at `http://localhost:3000`

## Build

```bash
# Create production build
npm run build

# Preview production build
npm run preview
```

## Project Structure

```
client/
├── src/
│   ├── services/
│   │   └── api.ts          # API client for backend communication
│   ├── types/
│   │   └── index.ts        # TypeScript type definitions
│   ├── App.tsx             # Main application component
│   ├── App.css             # Application styles
│   ├── main.tsx            # Application entry point
│   └── index.css           # Global styles
├── index.html              # HTML template
├── vite.config.ts          # Vite configuration
├── tsconfig.json           # TypeScript configuration
└── package.json            # Project dependencies
```

## API Integration

The frontend communicates with the Spring Boot backend through a proxy configuration in `vite.config.ts`:

- `/api/airports` - Get list of airports
- `/api/predict?dayOfWeek={day}&airportId={id}` - Get delay prediction

## Features in Detail

### Day of Week Selection
Choose from Monday through Sunday to see how delays vary by day.

### Airport Selection
Select from 70 major US airports sorted alphabetically.

### Delay Prediction
- **Delay Probability**: Likelihood of delays > 15 minutes
- **Model Confidence**: Reliability score of the prediction
- **Risk Level**: Visual indicator (LOW/MEDIUM/HIGH)

### Color Coding
- **Green**: Low risk (< 20% delay probability)
- **Yellow**: Medium risk (20-50% delay probability)
- **Red**: High risk (> 50% delay probability)

## Browser Support

- Chrome/Edge (latest)
- Firefox (latest)
- Safari (latest)

## Troubleshooting

### API Connection Issues

If you see "Failed to load airports" or "Failed to get prediction":

1. Ensure Spring Boot backend is running on port 8080
2. Ensure Python ML service is running on port 5000
3. Check browser console for CORS errors

### Port Already in Use

If port 3000 is already in use:

```bash
# Edit vite.config.ts and change the port
server: {
  port: 3001,  // Change to available port
  ...
}
```

## License

This project is part of the Flight Delay Prediction workshop.
