// REST controller exposing CRUD endpoints for ${section.label} at ${section.apiPath}.
package ${project.basePackage}.api;

import ${project.basePackage}.entity.${section.pascalName};
import ${project.basePackage}.repository.${section.pascalName}Repository;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("${section.apiPath}")
public class ${section.pascalName}Controller {

    private final ${section.pascalName}Repository repository;

    public ${section.pascalName}Controller(${section.pascalName}Repository repository) {
        this.repository = repository;
    }

    @GetMapping
    public List<${section.pascalName}> list() {
        return repository.findAll();
    }

    @GetMapping("/{id}")
    public ${section.pascalName} get(@PathVariable Long id) {
        return repository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "${section.pascalName} not found"));
    }

    @PostMapping
    public ResponseEntity<${section.pascalName}> create(@Valid @RequestBody ${section.pascalName} body) {
        body.setId(null);
        return ResponseEntity.status(HttpStatus.CREATED).body(repository.save(body));
    }

    @PutMapping("/{id}")
    public ${section.pascalName} update(@PathVariable Long id, @Valid @RequestBody ${section.pascalName} body) {
        ${section.pascalName} existing = repository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "${section.pascalName} not found"));
<#list section.fields as f>
        existing.${f.setterName}(body.${f.getterName}());
</#list>
        return repository.save(existing);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        if (!repository.existsById(id)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "${section.pascalName} not found");
        }
        repository.deleteById(id);
        return ResponseEntity.noContent().build();
    }
}
