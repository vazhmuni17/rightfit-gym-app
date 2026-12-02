package com.rightfit.rightfit_gym.dto;

import jakarta.validation.constraints.NotBlank;

public class LoginRequest {
    @NotBlank private String mobile;
    @NotBlank private String password;

    public String getMobile(){return mobile;} public void setMobile(String mobile){this.mobile=mobile;}
    public String getPassword(){return password;} public void setPassword(String password){this.password=password;}
}
