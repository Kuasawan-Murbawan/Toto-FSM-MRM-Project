<cfset attributes = {}>

<!--- merge url and form values into attributes --->
<!--- true is for allowing the new value overwrites the previous value --->
<cfset structAppend(attributes, url, true)>
<cfset structAppend(attributes, form, true)>

<cfparam name="attributes.fusebox" default="sec">
<cfparam name="attributes.fuseaction" default="">

<cfswitch expression="#lCase(trim(attributes.fusebox))#">
  <cfcase value="sec">
    <cfinclude template="sec/index.cfm">
  </cfcase>

  <cfcase value="usr">
    <cfinclude template="usr/index.cfm">
  </cfcase>

  <cfcase value="cli">
    <cfinclude template="cli/index.cfm">
  </cfcase>

  <cfcase value="job">
    <cfinclude template="job/index.cfm">
  </cfcase>

  <cfcase value="tech">
    <cfinclude template="tech/index.cfm">
  </cfcase>

  <cfdefaultcase>
    <cflocation url="index.cfm?fusebox=sec&fuseaction=dsp_login" addtoken="false">
  </cfdefaultcase>
</cfswitch>
