package com.rightfit.rightfit_gym.entity;

import jakarta.persistence.*;
import java.util.List;
import com.fasterxml.jackson.annotation.JsonIgnore;

@Entity
@Table(name="diet_plans")
public class DietPlan {
    @Id @GeneratedValue(strategy=GenerationType.IDENTITY)
    private Long id;
    private String title;
    private String dayLabel;
    private Integer targetCalories;
    private Integer protein;
    private Integer carbs;
    private Integer fats;
    private String imageUrl;
    private Boolean active = true;

    @OneToMany(mappedBy = "dietPlan", cascade = CascadeType.ALL, orphanRemoval = true)
    @JsonIgnore
    private List<DietMeal> meals;

    public Long getId(){return id;} public void setId(Long id){this.id=id;}
    public String getTitle(){return title;} public void setTitle(String title){this.title=title;}
    public String getDayLabel(){return dayLabel;} public void setDayLabel(String dayLabel){this.dayLabel=dayLabel;}
    public Integer getTargetCalories(){return targetCalories;} public void setTargetCalories(Integer targetCalories){this.targetCalories=targetCalories;}
    public Integer getProtein(){return protein;} public void setProtein(Integer protein){this.protein=protein;}
    public Integer getCarbs(){return carbs;} public void setCarbs(Integer carbs){this.carbs=carbs;}
    public Integer getFats(){return fats;} public void setFats(Integer fats){this.fats=fats;}
    public String getImageUrl(){return imageUrl;} public void setImageUrl(String imageUrl){this.imageUrl=imageUrl;}
    public Boolean getActive(){return active;} public void setActive(Boolean active){this.active=active;}
    public List<DietMeal> getMeals(){return meals;} public void setMeals(List<DietMeal> meals){this.meals=meals;}
}
