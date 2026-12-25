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
    public List<Map<String, Object>> list() {
        return repository.findAll().stream().map(this::view).toList();
    }

    private Map<String, Object> view(Message message) {
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("id", message.getId());
        result.putAll(mapper.readValue(message.getPayload(), Map.class));
        return result;
    }
}
