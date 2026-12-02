package com.rightfit.rightfit_gym.service;

import com.rightfit.rightfit_gym.entity.*;
import com.rightfit.rightfit_gym.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.LocalDate;
import java.util.List;

@Service
public class MembershipService {
    private final MembershipPlanRepository planRepo;
    private final UserMembershipRepository userMembershipRepo;
    private final UserRepository userRepo;

    public MembershipService(MembershipPlanRepository planRepo, UserMembershipRepository userMembershipRepo, UserRepository userRepo){
        this.planRepo=planRepo; this.userMembershipRepo=userMembershipRepo; this.userRepo=userRepo;
    }

    public List<MembershipPlan> getPlans(){ return planRepo.findAll(); }
    public MembershipPlan savePlan(MembershipPlan plan){ return planRepo.save(plan); }
    
    @Transactional
    public MembershipPlan updatePlan(Long id, MembershipPlan body){
        MembershipPlan p=planRepo.findById(id).orElseThrow(()->new RuntimeException("Plan not found"));
        p.setName(body.getName()); p.setDuration(body.getDuration()); p.setPrice(body.getPrice()); p.setBenefits(body.getBenefits()); p.setActive(body.getActive());
        return planRepo.save(p);
    }
    
    @Transactional
    public void deletePlan(Long id){ planRepo.deleteById(id); }

    @Transactional
    public UserMembership buyPlan(String mobile, Long planId){
        User user=userRepo.findByMobile(mobile).orElseThrow(()->new RuntimeException("User not found"));
        MembershipPlan plan=planRepo.findById(planId).orElseThrow(()->new RuntimeException("Plan not found"));
        UserMembership m=new UserMembership();
        m.setUser(user); m.setPlan(plan); m.setStartDate(LocalDate.now());
        m.setEndDate(LocalDate.now().plusMonths(durationToMonths(plan.getDuration())));
        m.setStatus("ACTIVE");
        return userMembershipRepo.save(m);
    }

    private int durationToMonths(String duration){
        if(duration==null) return 1;
        String d=duration.toLowerCase();
        if(d.contains("quarter")) return 3; if(d.contains("half")) return 6; if(d.contains("year")) return 12; return 1;
    }

    public List<UserMembership> myMemberships(String mobile){
        User user=userRepo.findByMobile(mobile).orElseThrow(()->new RuntimeException("User not found"));
        return userMembershipRepo.findByUserId(user.getId());
    }
}
