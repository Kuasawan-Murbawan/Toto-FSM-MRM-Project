
<cfparam name="attributes.path" default="">

<!--- EXTRACT the attributes path --->
<cfif len(trim(attributes.path)) AND compareNoCase(getBaseTemplatePath(), attributes.path) EQ 0>
  <cflocation url="../index.cfm?fusebox=sec&fuseaction=dsp_login" addtoken="false">
</cfif>