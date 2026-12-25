# Application settings for ${project.appName} backend.
# Override the port with SERVER_PORT if port 8080 is busy.
spring.application.name=${project.appKebab}
server.port=${r"${SERVER_PORT:8080}"}

# File-backed H2 database keeps contact messages across restarts.
spring.datasource.url=jdbc:h2:file:./messages
spring.datasource.driver-class-name=org.h2.Driver
spring.datasource.username=sa
spring.datasource.password=

# Auto-create tables from JPA entity classes on startup.
spring.jpa.hibernate.ddl-auto=update
spring.jpa.open-in-view=false

# Browser console for inspecting tables at /h2-console.
spring.h2.console.enabled=true
spring.h2.console.path=/h2-console
