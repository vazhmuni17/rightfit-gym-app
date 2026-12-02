package com.rightfit.rightfit_gym.dto;

public class PaymentRequest {
    private Long planId;
    private String method;
    private String transactionId;

    public Long getPlanId(){return planId;} public void setPlanId(Long planId){this.planId=planId;}
    public String getMethod(){return method;} public void setMethod(String method){this.method=method;}
    public String getTransactionId(){return transactionId;} public void setTransactionId(String transactionId){this.transactionId=transactionId;}
}
