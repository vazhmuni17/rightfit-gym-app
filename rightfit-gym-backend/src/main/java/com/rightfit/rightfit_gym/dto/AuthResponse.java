package com.rightfit.rightfit_gym.dto;

public class AuthResponse {
    private String token;
    private String tokenType = "Bearer";
    private Long userId;
    private String fullName;
    private String mobile;
    private String role;

    public AuthResponse(String token, Long userId, String fullName, String mobile, String role){
        this.token=token; this.userId=userId; this.fullName=fullName; this.mobile=mobile; this.role=role;
    }
    public String getToken(){return token;}
    public String getTokenType(){return tokenType;}
    public Long getUserId(){return userId;}
    public String getFullName(){return fullName;}
    public String getMobile(){return mobile;}
    public String getRole(){return role;}
}
