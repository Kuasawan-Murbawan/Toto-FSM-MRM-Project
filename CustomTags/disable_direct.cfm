<!--- get attributes.path from the calling file --->
<cfparam name="attributes.path" default="">

<!--- 1. check if attributes.path length is not 0 --->
<!--- 2. check if the calling file and base file is the same, if same eq 0--->
<!--- Example 1: success
                Access the login from index.cfm
                then login go to act_login, so
                attributes.path : act_login.cfm
                base path       : index.cfm
                because, its differnet then we allow
--->
<!--- Example 2: direct access
                If we directly access using url index.cfm?fusebox=usr&fuseaction=dsp_landing
                attributes.path : dsp_landing.cfm
                base path       : dsp_landing.cfm
                its the same so kick em
--->
<cfif len(trim(attributes.path)) AND compareNoCase(getBaseTemplatePath(), attributes.path) EQ 0>
  <cflocation url="../index.cfm?fusebox=sec&fuseaction=dsp_login" addtoken="false">
</cfif>