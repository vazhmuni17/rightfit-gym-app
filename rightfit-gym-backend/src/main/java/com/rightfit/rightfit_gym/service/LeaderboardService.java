package com.rightfit.rightfit_gym.service;

import com.rightfit.rightfit_gym.dto.challenge.LeaderboardEntryDto;
import com.rightfit.rightfit_gym.entity.User;
import com.rightfit.rightfit_gym.repository.RewardTransactionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
public class LeaderboardService {
    private final RewardTransactionRepository rewardTransactionRepository;

    public List<LeaderboardEntryDto> getLeaderboard() {
        List<Object[]> results = rewardTransactionRepository.getLeaderboard();
        List<LeaderboardEntryDto> leaderboard = new ArrayList<>();
        int rank = 1;
        for (Object[] row : results) {
            User user = (User) row[0];
            Long totalPoints = (Long) row[1];
            leaderboard.add(new LeaderboardEntryDto(
                    user.getId(),
                    user.getFullName(),
                    user.getProfileImageUrl(),
                    totalPoints.intValue(),
                    rank++
            ));
        }
        return leaderboard;
    }
}
