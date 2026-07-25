
# Reviewing Entra Conditional Access Configurations

## Why Review Conditional Access Configurations

Threat actors are taking advantage of two things for success. A big challenge is the vulneraiblities in these remote access devices on an organization's edge. But, why exploit a vulnerability when you can authenticate to the edge devices as a normal user. Remote access starts with the controls we have to manage them. Our remote access devices are configured to allow users to connect. These user accounts are tied to Multi-Factor Authentication (MFA) and user passwords. The use of applications (apps) extends the complexity of these authentications because some users are allowed to use apps and others are not. Many organizations turn to [Microsoft Entra ID (Entra)](https://learn.microsoft.com/en-us/entra/fundamentals/what-is-entra), previously known as Azure Active Directory (Azure AD), for managing remote access.

Large organizations have teams that are dedicated to managing Entra configuration and maintenance. In these cases the teams can leverage configuration tools to manage the complex associations between users, groups, applications, administrators, device types, and many other considerations. For smaller organizations these concerns are the same but the team is smaller, sometimes much smaller. A small cooperative, water utility, or industrial manufacturing administrative team may have set things up but they won't get back around to maintenance for a while. Commonly, their interactions with Entra are to make things work when users need it. This condition leads to operational scope creep and these is where implementation issues occur.

During a recent effort I was tasked with spending six hours reviewing an [Entra Conditional Access](https://www.microsoft.com/en-us/security/business/identity-access/microsoft-entra-conditional-access) implementation, identifying implementation issues, and making recommendations. This was the first time that I have looked into Entra's Conditional Access configuration. To start, the team provided me with read access to the Conditional Access area of the Entra admin center. This allowed me to see the policies and I clicked on a few to see what I was dealing with. I immediately noticed that these policies are a consolidation of other objects, similar to a firewall configuration. That knowledge made me realize that I needed to understand the objects before I could start reviewing the policy configurations.

Next, I turned to reviewing what automated analysis capabilities were out there. My initial searches identified some [Conditional Access Baseline projects](https://github.com/j0eyv/ConditionalAccessBaseline). A review of these showed that they are useful but they seem intended for simplifying larger and more complex implementations. I did not have the time to understand these or the overall complexity that would justify organizing a migration to using them. The small team constraint is real and learning new techniques takes time that is required for other administrative duties. I, and the administrative teams, did not have time to follow this path. There had to be another way.

To do this I turned to enterprise's [Microsoft Copilot](https://copilot.microsoft.com/) to give me a plan. I explained that I needed to analyze Entra Conditional Access by understanding the different configuration objects, first, to coordinate a review of the conditional access policies. Copilot analyzed the request, reviewed online resources, and then provided the following plan, which I have summarized here.

## Assessment Plan

The following management areas will be reviewed to answer specific questions. The Conditional Access policies implement each of these management areas as objects and integrate their configuration to manage access. Answer the questions about each of these areas prior to reviewing the policies.

> NOTE: Update these configurations, as required. This is a time constrained assessment. Improving configurations is not assessing a moving target. It is addressing implementation issues in real-time.

- **Named Locations**
  - Type IP Range or Country-based?
  - Purpose Office, VPN, datacenter, vendor?
  - Trusted Marked as Trusted? Why?
  - Scope Is the range overly broad?
  - Ownership Who owns the network?
  - Still Needed Is it still in use?
- **Authentication Strengths**
  - Which policies use them?
  - Are administrators using stronger authentication?
  - Is SMS still allowed for privileged accounts?
- **Authentication Context**
  - Where are they used?
  - What resources trigger them?
  - Are they still needed?
- **Custom Controls**
  - Where are they used?
  - What resources trigger them?
  - Are they still needed?
- **Policies**
  - Each policy has a collection of configurations that applies all the previous objects.

> NOTE: We are not providing examples here due to the sensitivity of information. Blurring objects takes time and requires approval that may not come. You can figure it out.

## Policy Review

The review of these objects will make understanding the policy configurations easier. However, the GUI for Entra Conditional Access policies is useful for configuration but not for analysis. In fact, using the Entra admin center GUI to perform a manual review of the policies is a risk because it is difficult for a human to correlate all of the policy details. The alternative, and better approach, is to export the policy into JSON files.

Conditional Access policy JSON files are a structured collection of the policies configuration. It contains all of the details in a single location and makes it much easier to review. While easier, the amount of text data in the file is still a visual challenge. Additionally, the individual files makes it difficult to understand coorelations and to have interviews with the administrators. A better method, for analysis and interviews, is to convert each of the JSON files into a CSV file with the same data. The JSON details can be converted into column-based representation of the information. Each policy becomes an individual row in the CSV file.

To this end, the PowerShell script 'Export-ConditionalAccessAudit.psl' script was generated. This script will read all of the policy files in a directory, convert the policy's configuration from JSON to CSV, and store each policy configuration as a new row to a CSV file. The resulting CSV file can be opened in Microsoft Excel and saved as an Exel file to preserve the original information and allow for marking during a review with administrators.

> NOTE: The resulting information will contain GUIDs for certain objects, such as accounts and applications. These GUIDs will require a manual pass to convert them into readable values. This can be automated with some PowerShell cmdlets, if they are installed. However, doing it manually helps to confirm the configurations and prepares the assessment team for the conversation with administrators.

## Results

Small teams are challenged with the amount of time and tools they can use to audit and maintain their remote access configurations. Time and money is not an excuse for insecure remote access configurations. These teams need to get creative to overcome these issues. Leaders also need to understand that periodic auditing, time, and sometime third-party help is required to ensure remote access is configured and maintained properly. Threat actors understand the difficulty of these technologies. Make it more difficult for them. Prevention starts with configuration. Detection occurs when the threat actors are forced to make multiple attempts to bypass or take advantage of a configuration. Response is required when the configurations cause alerts associated with suspicious and malicious activity.

> Prevent - Detect - Response - Recover - Restore
> Your journey starts here.

Go forth and do good things,
Don C. Weber
