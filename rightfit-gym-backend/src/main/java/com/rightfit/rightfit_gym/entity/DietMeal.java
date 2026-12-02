package com.rightfit.rightfit_gym.entity;

import jakarta.persistence.*;

@Entity
@Table(name="diet_meals")
public class DietMeal {
    @Id @GeneratedValue(strategy=GenerationType.IDENTITY)
    private Long id;

    @ManyToOne private DietPlan dietPlan;

    private String mealType;
    private String foodName;
    private Integer calories;
    private String imageUrl;

    public Long getId(){return id;} public void setId(Long id){this.id=id;}
    public DietPlan getDietPlan(){return dietPlan;} public void setDietPlan(DietPlan dietPlan){this.dietPlan=dietPlan;}
    public String getMealType(){return mealType;} public void setMealType(String mealType){this.mealType=mealType;}
    public String getFoodName(){return foodName;} public void setFoodName(String foodName){this.foodName=foodName;}
    public Integer getCalories(){return calories;} public void setCalories(Integer calories){this.calories=calories;}
    public String getImageUrl(){return imageUrl;} public void setImageUrl(String imageUrl){this.imageUrl=imageUrl;}
}
