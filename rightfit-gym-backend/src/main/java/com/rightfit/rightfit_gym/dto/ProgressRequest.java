package com.rightfit.rightfit_gym.dto;

public class ProgressRequest {
    private Double weight;
    private Double bmi;
    private Double chest;
    private Double waist;
    private Double arms;
    private String imageUrl;
    private String notes;

    public Double getWeight(){return weight;} public void setWeight(Double weight){this.weight=weight;}
    public Double getBmi(){return bmi;} public void setBmi(Double bmi){this.bmi=bmi;}
    public Double getChest(){return chest;} public void setChest(Double chest){this.chest=chest;}
    public Double getWaist(){return waist;} public void setWaist(Double waist){this.waist=waist;}
    public Double getArms(){return arms;} public void setArms(Double arms){this.arms=arms;}
    public String getImageUrl(){return imageUrl;} public void setImageUrl(String imageUrl){this.imageUrl=imageUrl;}
    public String getNotes(){return notes;} public void setNotes(String notes){this.notes=notes;}
}
