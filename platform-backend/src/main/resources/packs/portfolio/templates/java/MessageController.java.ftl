package ${project.basePackage}.api;

import ${project.basePackage}.model.Message;
import ${project.basePackage}.model.MessageRepository;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;
import tools.jackson.databind.ObjectMapper;

/** Contact API. GET is intended for the owner on a trusted local machine. */
@RestController
@RequestMapping("/api/messages")
public class MessageController {
    private final MessageRepository repository;
    private final ObjectMapper mapper;
    public MessageController(MessageRepository repository, ObjectMapper mapper) {
        this.repository = repository;
        this.mapper = mapper;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Object> create(@RequestBody Map<String, Object> input) {
        if (input == null || input.isEmpty()) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Message is empty");
<#list project.contactFields as field>
        Object ${field.name}Value = input.get("${field.name}");
<#if field.required>
        if (${field.name}Value == null || (${field.name}Value instanceof String text && text.isBlank())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "${field.label?replace('"', '\\"')} is required");
        }
</#if>
<#if field.email>
        if (${field.name}Value instanceof String emailText && !emailText.isBlank()
                && !emailText.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid ${field.label?replace('"', '\\"')}");
        }
</#if>
<#if field.stringType && field.hasMin>
        if (${field.name}Value instanceof String text && text.length() < ${field.minInt}) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "${field.label?replace('"', '\\"')} is too short");
        }
</#if>
<#if field.stringType && field.hasMax>
        if (${field.name}Value instanceof String text && text.length() > ${field.maxInt}) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "${field.label?replace('"', '\\"')} is too long");
        }
</#if>
<#if field.number && field.hasMin>
        if (${field.name}Value instanceof Number number && number.doubleValue() < ${field.min?c}) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "${field.label?replace('"', '\\"')} is too small");
        }
</#if>
<#if field.number && field.hasMax>
        if (${field.name}Value instanceof Number number && number.doubleValue() > ${field.max?c}) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "${field.label?replace('"', '\\"')} is too large");
        }
</#if>
</#list>
        for (Map.Entry<String, Object> entry : input.entrySet()) {
            if (entry.getValue() instanceof String value && value.length() > 5000) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Field is too long");
            }
        }
        Object email = input.get("email");
        if (email instanceof String value && !value.isBlank() && !value.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid email");
        }
        Message message = new Message();
        message.setPayload(mapper.writeValueAsString(input));
        return view(repository.save(message));
    }

    @GetMapping
    public List<Map<String, Object>> list(@RequestHeader(value = "X-Owner-Key", required = false) String ownerKey) {
        String configured = System.getenv("OWNER_KEY");
        if (configured == null || configured.isBlank() || !configured.equals(ownerKey)) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Owner key required");
        }
        return repository.findAll().stream().map(this::view).toList();
    }

    private Map<String, Object> view(Message message) {
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("id", message.getId());
        result.putAll(mapper.readValue(message.getPayload(), Map.class));
        return result;
    }
}
