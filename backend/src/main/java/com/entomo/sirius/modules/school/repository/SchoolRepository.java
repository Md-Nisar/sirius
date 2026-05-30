package com.entomo.sirius.modules.school.repository;

import com.entomo.sirius.modules.school.entity.School;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface SchoolRepository extends JpaRepository<School, Long> {

    Optional<School> findByCodeAndDeletedFalse(String code);
}
