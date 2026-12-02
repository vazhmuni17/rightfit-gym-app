package com.rightfit.rightfit_gym.service;

import com.rightfit.rightfit_gym.dto.PaymentRequest;
import com.rightfit.rightfit_gym.entity.*;
import com.rightfit.rightfit_gym.repository.*;
import org.springframework.stereotype.Service;
import java.util.List;

@Service
public class PaymentService {
    private final PaymentRepository paymentRepo;
    private final UserRepository userRepo;
    private final MembershipPlanRepository planRepo;

    public PaymentService(PaymentRepository paymentRepo, UserRepository userRepo, MembershipPlanRepository planRepo){
        this.paymentRepo=paymentRepo; this.userRepo=userRepo; this.planRepo=planRepo;
    }

    public Payment pay(String mobile, PaymentRequest req){
        User user=userRepo.findByMobile(mobile).orElseThrow(()->new RuntimeException("User not found"));
        MembershipPlan plan=planRepo.findById(req.getPlanId()).orElseThrow(()->new RuntimeException("Plan not found"));
        Payment p=new Payment();
        p.setUser(user); p.setPlan(plan); p.setAmount(plan.getPrice()); p.setMethod(req.getMethod()); p.setTransactionId(req.getTransactionId());
        return paymentRepo.save(p);
    }

    public List<Payment> myPayments(String mobile){
        User user=userRepo.findByMobile(mobile).orElseThrow(()->new RuntimeException("User not found"));
        return paymentRepo.findByUserId(user.getId());
    }

    public List<Payment> allPayments(){return paymentRepo.findAll();}
}
