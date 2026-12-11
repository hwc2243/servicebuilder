<#include "/functions.ftl">
package ${servicePackage};

<#assign imports +=  {
  dtoPackage + "." + entity.name?cap_first + "DTO": true,
  entityPackage + "." + entity.name?cap_first + "Entity": true,
  "java.util.List": true,
  "java.util.Set": true,
  "org.mapstruct.IterableMapping": true,
  "org.mapstruct.Mapper": true,
  "org.mapstruct.Mapping": true,
  "org.mapstruct.SubclassMapping": true,
  "org.mapstruct.Named": true
}>

<#list inheritedAndOwnRelateds(entity) as related>
  <#assign imports += {
    dtoPackage + "." + related.entityName?cap_first + "DTO": true,
    entityPackage + "." + related.entityName?cap_first + "Entity": true
  }>
  <#if entityMap[related.entityName].abstractEntity>
    <#list childEntities(entityMap[related.entityName]) as child>
      <#assign imports += {
        dtoPackage + "." + child.name?cap_first + "DTO": true,
        entityPackage + "." + child.name?cap_first + "Entity": true
      }>
    </#list>
  </#if>
</#list>

<@import imports/>

@Mapper(componentModel = "spring")
public interface ${entity.name?cap_first}Mapper {

  @Named("${entity.name}Default")
<#list inheritedAndOwnRelateds(entity) as related>
<#if isGeneratedApiIdReference(related) && !isTenantKeyOnly(entity, related)>
  @Mapping(target = "${related.name}Id", source = "${related.name}.${entityMap[related.entityName].key.name}")
<#elseif isApiObjectReference(related)>
  @Mapping(target = "${related.name}", source = "${related.name}", qualifiedByName = "${related.entityName}Default")
<#elseif !related.apiIdReference && !related.keyOnly && !isApiNoneReference(related)>
  @Mapping(target = "${related.name}", ignore = true)
</#if>
</#list>
  ${entity.name?cap_first}DTO toDto(${entity.name?cap_first}Entity entity);

  @Named("${entity.name}Shallow")
<#list entity.relateds as related>
<#if isApiObjectReference(related)>
  @Mapping(
      target = "${related.name}",
      source = "${related.name}",
      qualifiedByName = "${related.entityName}Default"
  )
</#if>
</#list>
  ${entity.name?cap_first}DTO toDtoShallow(${entity.name?cap_first}Entity entity);

<#list entity.relateds as related>
<#if isApiObjectReference(related) || isCollectionRelated(related)>
  <#assign relatedEntity = entityMap[related.entityName]>

  @Named("${related.entityName}Default")
  <#list inheritedAndOwnRelateds(relatedEntity) as nestedRelated>
<#if isGeneratedApiIdReference(nestedRelated) && !isTenantKeyOnly(relatedEntity, nestedRelated)>
  @Mapping(target = "${nestedRelated.name}Id", source = "${nestedRelated.name}.${entityMap[nestedRelated.entityName].key.name}")
<#elseif isApiObjectReference(nestedRelated)>
  @Mapping(target = "${nestedRelated.name}", ignore = true)
  </#if>
  </#list>
  <#if relatedEntity.abstractEntity>
  <#list childEntities(relatedEntity) as child>
  @SubclassMapping(source = ${child.name?cap_first}Entity.class, target = ${child.name?cap_first}DTO.class)
  </#list>
  </#if>
  ${related.entityName?cap_first}DTO ${related.entityName}ToDto(
      ${related.entityName?cap_first}Entity entity
  );

  <#if relatedEntity.abstractEntity>
  <#list childEntities(relatedEntity) as child>
  <#list inheritedAndOwnRelateds(child) as childRelated>
<#if isGeneratedApiIdReference(childRelated) && !isTenantKeyOnly(child, childRelated)>
  @Mapping(target = "${childRelated.name}Id", source = "${childRelated.name}.${entityMap[childRelated.entityName].key.name}")
<#elseif isApiObjectReference(childRelated)>
  @Mapping(target = "${childRelated.name}", ignore = true)
</#if>
  </#list>
  ${child.name?cap_first}DTO ${child.name}ToDto(${child.name?cap_first}Entity entity);
  </#list>
  </#if>

</#if>
</#list>

<#list entity.relateds as related>
<#if isApiObjectReference(related) || isCollectionRelated(related)>
  @IterableMapping(qualifiedByName = "${related.entityName}Default")
  ${related.collectionType.collectionType}<${related.entityName?cap_first}DTO> ${related.name}ToDtos(
      ${related.collectionType.collectionType}<${related.entityName?cap_first}Entity> entities
  );

</#if>
</#list>

<#if !entity.abstractEntity>
<#list inheritedAndOwnRelateds(entity) as related>
<#if isApiObjectReference(related) || isApiNoneReference(related)>
  @Mapping(target = "${related.name}", ignore = true)
<#elseif isExplicitApiIdReference(related) && !isTenantKeyOnly(entity, related)>
  @Mapping(target = "${related.name}", ignore = true)
</#if>
</#list>
  ${entity.name?cap_first}Entity toEntity(${entity.name?cap_first}DTO dto);

</#if>
  @IterableMapping(qualifiedByName = "${entity.name}Default")
  List<${entity.name?cap_first}DTO> toDtos(List<${entity.name?cap_first}Entity> entities);

  @IterableMapping(qualifiedByName = "${entity.name}Shallow")
  List<${entity.name?cap_first}DTO> toDtosShallow(List<${entity.name?cap_first}Entity> entities);

<#if !entity.abstractEntity>
  List<${entity.name?cap_first}Entity> toEntities(List<${entity.name?cap_first}DTO> dtos);
</#if>
}
