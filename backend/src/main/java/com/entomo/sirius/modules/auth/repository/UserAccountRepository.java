package com.entomo.sirius.modules.auth.repository;

import com.entomo.sirius.modules.auth.entity.UserAccount;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;

public interface UserAccountRepository extends JpaRepository<UserAccount, Long> {

    @EntityGraph(attributePaths = "roles")
    @Query("""
            SELECT u FROM UserAccount u
            WHERE u.email = :email AND u.deleted = false
              AND ((:schoolId IS NULL AND u.school IS NULL) OR u.school.id = :schoolId)
            """)
    Optional<UserAccount> findByEmailAndSchoolId(@Param("email") String email, @Param("schoolId") Long schoolId);

    @EntityGraph(attributePaths = "roles")
    Optional<UserAccount> findByUuidAndDeletedFalse(String uuid);
}
