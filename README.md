# PowerShell-Tool
To automate and enhance IT daily tasks with Active Directory.​
The script designed to help us in our daily tasks, and it’s divided to 3 sections:
- Users
- Groups
- Computers

In users section you will find multiple functions :
- Show user details “You have to enter the username, and it will show details like expiration date, password expiration, etc.”
- Add user to group “You have to enter the username and the group name, like (L THQ Thinkcell LIC GPO)”
- Remove user from a group “You have to enter the username and the group name, like (L THQ Thinkcell LIC GPO)”
- Disable user account “The script will disable the user account, move it to the disabled account OU, Set the expiration day as today and remove all the membership groups, Line manager and Phones from the user profile.”
- Create a new user account: This function will create the user account after entering the required details, then after that change the primary, Archive policy then add to the Loop group.
- Expiration date: This function will change the user’s expiration date.

In Groups section you can view the members of an AD group and export the results to .csv file.

In the Computers section, you can disable computer accounts and move it to the Disabled Computers OU.


Important notes for using the script: 
- All dates must be entered in dd/mm/yyyy format.
- When working with user-related functions, enter the username in the format firstname.lastname. Do not use the email address or display name.
- Enter group names in this format: "Group Example 1"
- Be cautious when using the account disable functions.
- Creating new accounts:
    Always check if the same username already exists.
    If it exists, update all attributes and append “1” to the username
    When creating a new user, update the full name and remove any dots (.) from it.
- When exporting users of a group, the .csv file will be saved to: D:\Group's user - SD team\

