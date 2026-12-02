package com.rightfit.rightfit_gym.entity;

import jakarta.persistence.*;
import java.util.List;
import com.fasterxml.jackson.annotation.JsonIgnore;

@Entity
@Table(name="workout_plans")
public class WorkoutPlan {
    @Id @GeneratedValue(strategy=GenerationType.IDENTITY)
    private Long id;
    private String title;
    private String dayLabel;
    private String goal;
    private String level;
    private String imageUrl;
    private Boolean active = true;

    @OneToMany(mappedBy = "workoutPlan", cascade = CascadeType.ALL, orphanRemoval = true)
    @JsonIgnore
    private List<Exercise> exercises;

    public Long getId(){return id;} public void setId(Long id){this.id=id;}
    public String getTitle(){return title;} public void setTitle(String title){this.title=title;}
    public String getDayLabel(){return dayLabel;} public void setDayLabel(String dayLabel){this.dayLabel=dayLabel;}
    public String getGoal(){return goal;} public void setGoal(String goal){this.goal=goal;}
    public String getLevel(){return level;} public void setLevel(String level){this.level=level;}
    public String getImageUrl(){return imageUrl;} public void setImageUrl(String imageUrl){this.imageUrl=imageUrl;}
    public Boolean getActive(){return active;} public void setActive(Boolean active){this.active=active;}
    public List<Exercise> getExercises(){return exercises;} public void setExercises(List<Exercise> exercises){this.exercises=exercises;}
}
