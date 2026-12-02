package com.rightfit.rightfit_gym.repository;

import com.rightfit.rightfit_gym.entity.UserMembership;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface UserMembershipRepository extends JpaRepository<UserMembership, Long> {

    List<UserMembership> findByUserId(Long userId);

}
