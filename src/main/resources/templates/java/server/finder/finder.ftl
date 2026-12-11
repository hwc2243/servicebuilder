<#include "/functions.ftl">
<#macro finder_preprocessor finder>
<#assign finderName = "">
<#assign finderAttributes = "">
<#assign finderArguments = "">
<#assign finderParameters = "">
<#assign finderPersistenceParameters = "">
<#assign finderServiceParameters = "">
<#assign finderCollectionRelated = "">
<#assign finderTenantScoped = finder.tenantScoped>
<#if finder.name?has_content>
<#assign finderCollectionRelated = inheritedRelated(entity, finder.finderAttributes?first.name)>
<#assign finderCollectionEntity = entityMap[finderCollectionRelated.entityName]>
<#assign finderName = "findBy">
<#assign finderAttributes = finder.name?cap_first>
<#assign finderArguments = finder.name>
<#assign finderPersistenceParameters = finderCollectionEntity.name?cap_first + "Entity " + finder.name>
<#assign finderServiceParameters = finderCollectionEntity.name?cap_first + "DTO " + finder.name>
<#else>
<#list finder.finderAttributes as finderAttribute>
<#assign finderArgumentName = finderAttribute.name>
<#assign parameterJavaType = "">
<#assign finderRelated = inheritedRelated(entity, finderAttribute.name)>
<#--
  A tenant-scoped finder already receives the tenant discriminator as its
  leading predicate and argument. Do not add it a second time when the finder
  explicitly references either the discriminator attribute itself or a
  key-only relation backed by that same column (for example,
  organization -> organizationId).
-->
<#assign finderUsesTenantDiscriminator = entity.multitenant && finderTenantScoped
    && tenantDiscriminator??
    && (finderAttribute.name == tenantDiscriminator.name
        || (finderRelated?has_content
            && finderRelated.apiIdReference
            && finderRelated.name + "Id" == tenantDiscriminator.name))>
<#if !finderUsesTenantDiscriminator>
<#if finderAttributes?length != 0><#assign finderAttributes += "And"></#if>
<#if finderRelated?has_content>
<#assign finderAttributes += finderRelated.name?cap_first + "Id">
<#assign finderArgumentName = finderRelated.name + "Id">
<#assign relatedEntity = entityMap[finderRelated.entityName]>
<#assign parameterJavaType = relatedEntity.key.type.javaType>
<#else>
<#assign finderParameter = inheritedAttribute(entity, finderAttribute.name)>
<#assign finderParameterOwner = attributeOwner(entity, finderAttribute.name)>
<#assign finderAttributes += finderParameter.name?cap_first>
<#if finderParameter.type.value == "enum">
<#if finderParameter.enumClass?has_content>
<#assign parameterJavaType = finderParameter.enumClass>
<#assign imports += { finderParameter.enumClass : true }>
<#else>
<#assign parameterJavaType = finderParameterOwner.name?cap_first + finderParameter.name?cap_first>
<#assign imports += { modelPackage + "." + parameterJavaType : true }>
</#if>
<#else>
<#assign parameterJavaType = finderParameter.type.javaType>
</#if>
</#if>
<#if finderArguments?length != 0><#assign finderArguments += ", "><#assign finderParameters += ", "></#if>
<#assign finderArguments += finderArgumentName>
<#assign finderParameters += parameterJavaType>
<#assign finderParameters += " ">
<#assign finderParameters += finderArgumentName>
</#if>
<#if finder.unique>
<#assign finderName = "findFirstBy">
<#assign finderReturn = "T">
<#else>
<#assign finderName = "findBy">
<#assign finderReturn = "List<T>">
</#if>
</#list>
</#if>
</#macro>
