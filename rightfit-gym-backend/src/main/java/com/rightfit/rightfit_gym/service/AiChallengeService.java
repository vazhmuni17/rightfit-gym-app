package com.rightfit.rightfit_gym.service;

import com.rightfit.rightfit_gym.entity.Challenge;
import com.rightfit.rightfit_gym.entity.User;
import com.rightfit.rightfit_gym.entity.enums.ChallengePeriod;
import com.rightfit.rightfit_gym.entity.enums.ChallengeType;
import com.rightfit.rightfit_gym.repository.ChallengeRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
public class AiChallengeService {
    private final ChallengeRepository challengeRepository;

    public List<Challenge> generatePersonalizedChallenges(User user) {
        // Simple rule-based generation
        List<Challenge> challenges = new ArrayList<>();

        // Example: If user has a fitness goal of weight loss
        if ("Weight Loss".equalsIgnoreCase(user.getFitnessGoal())) {
            Challenge weightLossChallenge = new Challenge();
            weightLossChallenge.setTitle("AI: Calorie Crusher");
            weightLossChallenge.setDescription("Burn 500 calories today tailored for your weight loss goal.");
            weightLossChallenge.setType(ChallengeType.CALORIE_BURN);
            weightLossChallenge.setPeriod(ChallengePeriod.DAILY);
            weightLossChallenge.setTargetValue(500);
            weightLossChallenge.setRewardPoints(50);
            weightLossChallenge.setStartDate(LocalDateTime.now());
            weightLossChallenge.setEndDate(LocalDateTime.now().plusDays(1));
            weightLossChallenge.setAiGenerated(true);
            challenges.add(challengeRepository.save(weightLossChallenge));
        }

        // Example: Step challenge for everyone
        Challenge stepChallenge = new Challenge();
        stepChallenge.setTitle("AI: Step Up!");
        stepChallenge.setDescription("Complete 10,000 steps today.");
        stepChallenge.setType(ChallengeType.STEP_COUNT);
        stepChallenge.setPeriod(ChallengePeriod.DAILY);
        stepChallenge.setTargetValue(10000);
        stepChallenge.setRewardPoints(30);
        stepChallenge.setStartDate(LocalDateTime.now());
        stepChallenge.setEndDate(LocalDateTime.now().plusDays(1));
        stepChallenge.setAiGenerated(true);
        challenges.add(challengeRepository.save(stepChallenge));

        return challenges;
    }
}
