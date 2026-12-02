package com.rightfit.rightfit_gym.repository;

import com.rightfit.rightfit_gym.entity.Payment;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface PaymentRepository extends JpaRepository<Payment, Long> {
    List<Payment> findTop5ByOrderByPaidAtDesc();
    List<Payment> findByUserId(Long userId);
}
