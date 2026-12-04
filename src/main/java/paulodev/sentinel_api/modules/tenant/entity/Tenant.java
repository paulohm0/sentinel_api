package paulodev.sentinel_api.modules.tenant.entity;

import jakarta.persistence.*;
import lombok.*;
import paulodev.sentinel_api.modules.contract.Contract;
import paulodev.sentinel_api.modules.user.entity.User;

import java.util.List;
import java.util.UUID;

@Entity
@Getter
@Setter
@NoArgsConstructor
@Table(name = "tb_tenants",
        uniqueConstraints = {
            @UniqueConstraint(name = "uk_tenants_user_cpf", columnNames = {"user_id", "cpf"}),
            @UniqueConstraint(name = "uk_tenants_user_email", columnNames = {"user_id", "email"})
        }
)
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
public class Tenant {

    @Id
    @EqualsAndHashCode.Include
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id", updatable = false, nullable = false)
    private UUID id;

    @Column(name = "name", nullable = false)
    private String name;

    @Column(name = "email", nullable = false)
    private String email;

    @Column(name = "phone_number", nullable = false)
    private String phoneNumber;

    @Column(name = "cpf", nullable = false)
    private String cpf;

    @Enumerated(EnumType.STRING)
    @Column(name = "tenant_status", nullable = false)
    private TenantStatus tenantStatus;

    @OneToMany(mappedBy = "tenant")
    private List<Contract> contracts;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id",nullable = false)
    private User user;

    public Tenant(String name, String email, String phoneNumber, String cpf, User user) {
        this.name = name;
        this.email = email;
        this.phoneNumber = phoneNumber;
        this.cpf = cpf;
        this.user = user;
        this.tenantStatus = TenantStatus.ACTIVE;
    }
}
