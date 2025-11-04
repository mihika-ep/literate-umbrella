package com.flightdelay.model;

public class DelayPrediction {
    private double delayProbability;
    private double confidence;

    public DelayPrediction() {}

    public DelayPrediction(double delayProbability, double confidence) {
        this.delayProbability = delayProbability;
        this.confidence = confidence;
    }

    public double getDelayProbability() {
        return delayProbability;
    }

    public void setDelayProbability(double delayProbability) {
        this.delayProbability = delayProbability;
    }

    public double getConfidence() {
        return confidence;
    }

    public void setConfidence(double confidence) {
        this.confidence = confidence;
    }
}
