package com.rightfit.rightfit_gym.repository;

import com.rightfit.rightfit_gym.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByMobile(String mobile);
    Optional<User> findByEmail(String email);
    boolean existsByMobile(String mobile);
    boolean existsByEmail(String email);
    List<User> findTop5ByOrderByCreatedAtDesc();
    List<User> findByRole(String role);
    long countByRole(String role);
}
