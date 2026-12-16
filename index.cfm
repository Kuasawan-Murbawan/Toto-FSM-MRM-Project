<cfset attributes = {}>
<cfset structAppend(attributes, url, true)>
<cfset structAppend(attributes, form, true)>

<cfparam name="attributes.fusebox" default="sec">
<cfparam name="attributes.fuseaction" default="">

<cfswitch expression="#lCase(attributes.fusebox)#">
  <cfcase value="sec">
    <cfinclude template="sec/index.cfm">
  </cfcase>

  <cfcase value="usr">
    <cfinclude template="usr/index.cfm">
  </cfcase>

  <cfdefaultcase>
    <cflocation url="index.cfm?fusebox=sec&fuseaction=dsp_login" addtoken="false">
  </cfdefaultcase>
</cfswitch>
