package com.rightfit.rightfit_gym.dto.ai;

import java.util.List;

public class FoodAnalysisResponse {
    private String foodName;
    private Double calories;
    private Double protein;
    private Double carbs;
    private Double fats;
    private String confidence;
    private List<String> healthTips;

    public String getFoodName() { return foodName; }
    public void setFoodName(String foodName) { this.foodName = foodName; }
    public Double getCalories() { return calories; }
    public void setCalories(Double calories) { this.calories = calories; }
    public Double getProtein() { return protein; }
    public void setProtein(Double protein) { this.protein = protein; }
    public Double getCarbs() { return carbs; }
    public void setCarbs(Double carbs) { this.carbs = carbs; }
    public Double getFats() { return fats; }
    public void setFats(Double fats) { this.fats = fats; }
    public String getConfidence() { return confidence; }
    public void setConfidence(String confidence) { this.confidence = confidence; }
    public List<String> getHealthTips() { return healthTips; }
    public void setHealthTips(List<String> healthTips) { this.healthTips = healthTips; }
}
