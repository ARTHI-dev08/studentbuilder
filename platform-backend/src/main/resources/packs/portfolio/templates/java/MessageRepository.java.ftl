package ${project.basePackage}.model;

import org.springframework.data.jpa.repository.JpaRepository;

/** JPA supplies the basic insert and list operations. */
public interface MessageRepository extends JpaRepository<Message, Long> {}
