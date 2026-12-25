{
  "appName": "${project.appName?json_string}",
  "theme": "${project.theme?json_string}",
  "pages": [
  <#list project.sections as page>
    {
      "name": "${page.name?json_string}",
      "label": "${page.label?json_string}",
      "sections": [
      <#list page.portfolioSections as section>
        {
          "name": "${section.name?json_string}",
          "label": "${section.label?json_string}",
          "type": "${section.type?json_string}",
          "fields": [
          <#list section.fields as field>
            { "name": "${field.name?json_string}", "label": "${field.label?json_string}", "type": "${field.type?json_string}", "value": "${field.defaultValue?json_string}", "placeholder": "${field.placeholder?json_string}", "required": ${field.required?c} }<#sep>,</#list>
          ]
        }<#sep>,</#list>
      ]
    }<#sep>,</#list>
  ]
}
