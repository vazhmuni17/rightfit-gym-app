package com.rightfit.rightfit_gym.entity;

import jakarta.persistence.*;

@Entity
@Table(name="exercises")
public class Exercise {
    @Id @GeneratedValue(strategy=GenerationType.IDENTITY)
    private Long id;

    @ManyToOne private WorkoutPlan workoutPlan;

    private String name;
    private String sets;
    private String reps;
    private String imageUrl;
    private Integer displayOrder;

    public Long getId(){return id;} public void setId(Long id){this.id=id;}
    public WorkoutPlan getWorkoutPlan(){return workoutPlan;} public void setWorkoutPlan(WorkoutPlan workoutPlan){this.workoutPlan=workoutPlan;}
    public String getName(){return name;} public void setName(String name){this.name=name;}
    public String getSets(){return sets;} public void setSets(String sets){this.sets=sets;}
    public String getReps(){return reps;} public void setReps(String reps){this.reps=reps;}
    public String getImageUrl(){return imageUrl;} public void setImageUrl(String imageUrl){this.imageUrl=imageUrl;}
    public Integer getDisplayOrder(){return displayOrder;} public void setDisplayOrder(Integer displayOrder){this.displayOrder=displayOrder;}
}
