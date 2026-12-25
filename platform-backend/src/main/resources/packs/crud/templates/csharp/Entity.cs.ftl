// Entity and input validation for ${section.label}.
using System.ComponentModel.DataAnnotations;
using Microsoft.EntityFrameworkCore;

namespace GeneratedApp.Models;

public class ${section.pascalName}
{
    public long Id { get; set; }
<#list section.fields as f>
<#if f.required>
    [Required(ErrorMessage = "${f.label?replace('"', '\\"')} is required")]
</#if>
<#if f.email>
    [RegularExpression(@"^[^\s@]+@[^\s@]+\.[^\s@]+$", ErrorMessage = "Enter a valid email address")]
</#if>
<#if f.stringType && (f.hasMin || f.hasMax)>
    [StringLength(<#if f.hasMax>${f.maxInt}<#else>5000</#if><#if f.hasMin>, MinimumLength = ${f.minInt}</#if>)]
</#if>
<#if f.number && f.hasMin && f.hasMax>
    [Range(${f.min?c}, ${f.max?c})]
</#if>
    public ${f.targetType}<#if f.stringType>?</#if> ${f.pascalName} { get; set; }
</#list>
}
