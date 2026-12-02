package com.rightfit.rightfit_gym.repository;

import com.rightfit.rightfit_gym.entity.RewardTransaction;
import com.rightfit.rightfit_gym.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import java.util.List;

public interface RewardTransactionRepository extends JpaRepository<RewardTransaction, Long> {
    List<RewardTransaction> findByUserOrderByCreatedAtDesc(User user);

    @Query("SELECT SUM(r.points) FROM RewardTransaction r WHERE r.user = :user")
    Integer getTotalPointsByUser(User user);

    @Query("SELECT r.user, SUM(r.points) as totalPoints FROM RewardTransaction r GROUP BY r.user ORDER BY totalPoints DESC")
    List<Object[]> getLeaderboard();
}
