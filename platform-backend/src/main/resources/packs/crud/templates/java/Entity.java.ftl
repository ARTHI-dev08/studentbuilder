// JPA entity representing the ${section.label} table.
package ${project.basePackage}.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
<#if section.hasDateField>
import java.time.LocalDate;
</#if>
<#if section.hasMinNumberConstraint>
import jakarta.validation.constraints.DecimalMin;
</#if>
<#if section.hasMaxNumberConstraint>
import jakarta.validation.constraints.DecimalMax;
</#if>
<#if section.hasEmailField>
import jakarta.validation.constraints.Email;
</#if>
<#if section.hasRequiredStringField>
import jakarta.validation.constraints.NotBlank;
</#if>
<#if section.hasRequiredNonStringField>
import jakarta.validation.constraints.NotNull;
</#if>
<#if section.hasSizeConstraint>
import jakarta.validation.constraints.Size;
</#if>

@Entity
@Table(name = "${section.tableName}")
public class ${section.pascalName} {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

<#list section.fields as f>
<#if f.required && f.stringType>
    @NotBlank(message = "${f.label} is required")
<#elseif f.required && !f.stringType>
    @NotNull(message = "${f.label} is required")
</#if>
<#if f.email>
    @Email(regexp = "^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", message = "${f.label} must be a valid email address (e.g. name@college.edu)")
</#if>
<#if f.stringType && !f.booleanField && (f.hasMin || f.hasMax)>
    @Size(<#if f.hasMin>min = ${f.minInt}</#if><#if f.hasMin && f.hasMax>, </#if><#if f.hasMax>max = ${f.maxInt}</#if>, message = "${f.label} length is out of range")
</#if>
<#if f.number && f.hasMin>
    @DecimalMin(value = "${f.min}", message = "${f.label} must be at least ${f.min}")
</#if>
<#if f.number && f.hasMax>
    @DecimalMax(value = "${f.max}", message = "${f.label} must be at most ${f.max}")
</#if>
    @Column(name = "${f.columnName}"<#if f.longText>, columnDefinition = "TEXT"</#if><#if f.unique>, unique = true</#if><#if f.required>, nullable = false</#if>)
    private ${f.targetType} ${f.name};

</#list>
    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

<#list section.fields as f>
    public ${f.targetType} ${f.getterName}() {
        return ${f.name};
    }

    public void ${f.setterName}(${f.targetType} ${f.name}) {
        this.${f.name} = ${f.name};
    }

</#list>
}
