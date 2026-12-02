package com.rightfit.rightfit_gym.entity;

import jakarta.persistence.*;
import java.time.LocalDate;

@Entity
@Table(name="progress")
public class Progress {
    @Id @GeneratedValue(strategy=GenerationType.IDENTITY)
    private Long id;

    @ManyToOne private User user;

    private LocalDate progressDate;
    private Double weight;
    private Double bmi;
    private Double chest;
    private Double waist;
    private Double arms;
    
    private Integer caloriesConsumed = 0;
    private Double waterLiters = 0.0;
    
    private String imageUrl; // For Before/After photos
    private String notes;

    public Long getId(){return id;} public void setId(Long id){this.id=id;}
    public User getUser(){return user;} public void setUser(User user){this.user=user;}
    public LocalDate getProgressDate(){return progressDate;} public void setProgressDate(LocalDate progressDate){this.progressDate=progressDate;}
    public Double getWeight(){return weight;} public void setWeight(Double weight){this.weight=weight;}
    public Double getBmi(){return bmi;} public void setBmi(Double bmi){this.bmi=bmi;}
    public Double getChest(){return chest;} public void setChest(Double chest){this.chest=chest;}
    public Double getWaist(){return waist;} public void setWaist(Double waist){this.waist=waist;}
    public Double getArms(){return arms;} public void setArms(Double arms){this.arms=arms;}
    public Integer getCaloriesConsumed(){return caloriesConsumed;} public void setCaloriesConsumed(Integer caloriesConsumed){this.caloriesConsumed=caloriesConsumed;}
    public Double getWaterLiters(){return waterLiters;} public void setWaterLiters(Double waterLiters){this.waterLiters=waterLiters;}
    public String getImageUrl(){return imageUrl;} public void setImageUrl(String imageUrl){this.imageUrl=imageUrl;}
    public String getNotes(){return notes;} public void setNotes(String notes){this.notes=notes;}
}
