import joblib
import numpy as np

# Load the model
model = joblib.load('../data/flight_delay_model.joblib')

# Print model information
print("Model type:", type(model))
print("\nModel attributes:")
print(dir(model))

if hasattr(model, 'feature_names_in_'):
    print("\nFeature names:", model.feature_names_in_)
if hasattr(model, 'n_features_in_'):
    print("Number of features expected:", model.n_features_in_)

# Try to understand the model structure
if hasattr(model, 'named_steps'):
    print("\nPipeline steps:")
    for name, step in model.named_steps.items():
        print(f"  - {name}: {type(step)}")
