package paulodev.sentinel_api.modules.tenant.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import paulodev.sentinel_api.modules.tenant.entity.Tenant;

import java.util.Optional;
import java.util.UUID;

@Repository
public interface TenantRepository extends JpaRepository<Tenant, UUID> {

    @Query("SELECT t FROM Tenant t WHERE t.id = :tenantId AND t.user.id = :userId")
    Optional<Tenant> findByIdAndUser(@Param("tenantId") UUID tenantId, @Param("userId") UUID userId);
}
