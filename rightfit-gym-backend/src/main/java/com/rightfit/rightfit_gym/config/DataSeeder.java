package com.rightfit.rightfit_gym.config;

import com.rightfit.rightfit_gym.entity.*;
import com.rightfit.rightfit_gym.repository.*;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.password.PasswordEncoder;
import java.time.LocalDate;
import java.util.List;

@Configuration
public class DataSeeder {
    @Bean
    CommandLineRunner seedData(
            UserRepository userRepo,
            MembershipPlanRepository planRepo,
            WorkoutPlanRepository workoutRepo,
            ExerciseRepository exerciseRepo,
            DietPlanRepository dietRepo,
            DietMealRepository mealRepo,
            ReportRepository reportRepo,
            ProgressRepository progressRepository,
            UserMembershipRepository userMembershipRepository,
            ChallengeRepository challengeRepo,
            BadgeRepository badgeRepo,
            GymConfigRepository configRepo,
            PasswordEncoder passwordEncoder
    ){
        return args -> {
            // 0. Gym Config
            if (configRepo.count() == 0) {
                GymConfig config = new GymConfig();
                config.setId(1L);
                config.setGymName("RightFit Gym");
                configRepo.save(config);
            }
            // 1. Admin User
            if(!userRepo.existsByMobile("9999999999") && !userRepo.existsByEmail("admin@rightfit.com")){
                User admin=new User();
                admin.setFullName("RightFit Admin");
                admin.setMobile("9999999999");
                admin.setEmail("admin@rightfit.com");
                admin.setPassword(passwordEncoder.encode("admin123"));
                admin.setRole("ADMIN");
                admin.setAdminLabel("Super Admin");
                userRepo.save(admin);
            }

            // 2. Reports
            if (reportRepo.count() == 0) {
                List<Report> reports = List.of(
                    createReport("Member Enrollment Report", "Summary of new member signups", "Completed", "MEMBERS"),
                    createReport("Attendance Analysis Report", "Monthly attendance overview", "Completed", "ATTENDANCE"),
                    createReport("Revenue Statement", "Monthly income and expenses", "Completed", "FINANCE"),
                    createReport("Membership Plan Distribution", "Distribution of plans purchased", "Completed", "MEMBERSHIP"),
                    createReport("Trainer Performance Report", "Trainer wise performance", "In Progress", "MEMBERS"),
                    createReport("Diet Plan Usage Report", "Diet plan usage by members", "Completed", "ATTENDANCE")
                );
                reportRepo.saveAll(reports);
            }

            // 3. Membership Plans
            if(planRepo.count()==0){
                MembershipPlan basic=new MembershipPlan();
                basic.setName("Basic Plan"); basic.setDuration("Monthly"); basic.setPrice(999.0); basic.setBenefits("Gym Access, Basic Workout Plan, Basic Diet Plan");
                planRepo.save(basic);

                MembershipPlan gold=new MembershipPlan();
                gold.setName("Gold Plan"); gold.setDuration("Monthly"); gold.setPrice(1999.0); gold.setBenefits("Gym Access, Personalised Workout, Personalised Diet, 4 PT Sessions, Priority Support");
                planRepo.save(gold);

                MembershipPlan quarterly=new MembershipPlan();
                quarterly.setName("Silver Saver"); quarterly.setDuration("Quarterly"); quarterly.setPrice(2499.0); quarterly.setBenefits("Gym Access, Workout Plan, Diet Plan, 2 PT Sessions");
                planRepo.save(quarterly);

                MembershipPlan halfYearly=new MembershipPlan();
                halfYearly.setName("Premium 6"); halfYearly.setDuration("Half Yearly"); halfYearly.setPrice(4499.0); halfYearly.setBenefits("Gym Access, Personalised Workout, Personalised Diet, 12 PT Sessions");
                planRepo.save(halfYearly);

                MembershipPlan yearly=new MembershipPlan();
                yearly.setName("Elite Annual"); yearly.setDuration("Yearly"); yearly.setPrice(7999.0); yearly.setBenefits("Full Gym Access, Expert Coaching, Advanced Diet, Unlimited PT, Spa Access");
                planRepo.save(yearly);
            }

            // Workout plans and Diet plans seeding removed to allow custom admin plan testing

            // Seed initial progress for demo
            User demoUser = userRepo.findByMobile("9999999999").orElse(null);
            if (demoUser != null && progressRepository.findByUserIdAndProgressDate(demoUser.getId(), LocalDate.now()).isEmpty()) {
                Progress p = new Progress();
                p.setUser(demoUser);
                p.setProgressDate(LocalDate.now());
                p.setWeight(75.0);
                p.setCaloriesConsumed(1200);
                p.setWaterLiters(1.5);
                progressRepository.save(p);
            }

            // 7. Seed demo user membership if not exists
            if (demoUser != null && userMembershipRepository.findByUserId(demoUser.getId()).isEmpty()) {
                MembershipPlan gold = planRepo.findByName("Gold Plan").orElse(null);
                if (gold != null) {
                    UserMembership m = new UserMembership();
                    m.setUser(demoUser);
                    m.setPlan(gold);
                    m.setStartDate(LocalDate.now().minusDays(10));
                    m.setEndDate(LocalDate.now().plusMonths(6));
                    m.setStatus("ACTIVE");
                    userMembershipRepository.save(m);
                }
            }

            // 8. Challenges
            if (challengeRepo.count() == 0) {
                Challenge c1 = new Challenge();
                c1.setTitle("Morning Jogger");
                c1.setDescription("Run 5km every morning for a week.");
                c1.setType(com.rightfit.rightfit_gym.entity.enums.ChallengeType.STEP_COUNT);
                c1.setPeriod(com.rightfit.rightfit_gym.entity.enums.ChallengePeriod.WEEKLY);
                c1.setTargetValue(35000);
                c1.setRewardPoints(100);
                c1.setStartDate(java.time.LocalDateTime.now());
                c1.setEndDate(java.time.LocalDateTime.now().plusWeeks(1));
                challengeRepo.save(c1);

                Challenge c2 = new Challenge();
                c2.setTitle("Plank Master");
                c2.setDescription("Hold a plank for 3 minutes.");
                c2.setType(com.rightfit.rightfit_gym.entity.enums.ChallengeType.WORKOUT_COUNT);
                c2.setPeriod(com.rightfit.rightfit_gym.entity.enums.ChallengePeriod.DAILY);
                c2.setTargetValue(1);
                c2.setRewardPoints(20);
                c2.setStartDate(java.time.LocalDateTime.now());
                c2.setEndDate(java.time.LocalDateTime.now().plusDays(1));
                challengeRepo.save(c2);
            }

            // 9. Badges
            if (badgeRepo.count() == 0) {
                Badge b1 = new Badge();
                b1.setName("Early Bird");
                b1.setDescription("Earned for completing 5 morning workouts.");
                b1.setCategory(com.rightfit.rightfit_gym.entity.enums.BadgeCategory.WORKOUT);
                b1.setPointsRequired(50);
                badgeRepo.save(b1);

                Badge b2 = new Badge();
                b2.setName("Consistent");
                b2.setDescription("Earned for a 7-day workout streak.");
                b2.setCategory(com.rightfit.rightfit_gym.entity.enums.BadgeCategory.STREAK);
                b2.setPointsRequired(150);
                badgeRepo.save(b2);
            }
        };
    }

    private Report createReport(String name, String desc, String status, String type) {
        Report r = new Report();
        r.setName(name);
        r.setDescription(desc);
        r.setStatus(status);
        r.setType(type);
        return r;
    }
}
