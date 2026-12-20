// Spring Data JPA repository providing database operations for ${section.pascalName}.
package ${project.basePackage}.repository;

import ${project.basePackage}.entity.${section.pascalName};
import org.springframework.data.jpa.repository.JpaRepository;

public interface ${section.pascalName}Repository extends JpaRepository<${section.pascalName}, Long> {
}
