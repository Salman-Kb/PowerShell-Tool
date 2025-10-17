# Import Active Directory module
Import-Module ActiveDirectory

#(User-1) Function to show user details
function Show-UserDetails {
    $User = Read-Host "Please enter the username (firstname.lastname)"
    Get-ADUser -Identity $User -Properties SamAccountName, DisplayName, Title, Manager, Department, `
    Enabled, LastLogonDate, LockedOut, passwordlastset, LockOutTime, AccountExpirationDate, PasswordExpired, MemberOf
}

#(User-2) Function to add user to a group
function Add-UserToGroup {
    $User = Read-Host "Please enter the username (firstname.lastname)"
    $Group = Read-Host "Please enter the Group name"
    Add-ADGroupMember -Identity $Group -Members $User
    Write-Host "User $User has been added to group $Group."
}

#(User-3) Function to remove user from a group
function Remove-UserFromGroup {
    $User = Read-Host "Please enter the username (firstname.lastname)"
    $Group = Read-Host "Please enter the Group name"
    Remove-ADGroupMember -Identity $Group -Members $User -Confirm:$false
    Write-Host "User $User has been removed from group $Group."
}

#(User-4)Function to disable the account
function Disable-UserAccount {
    Write-Output "Please be Carefule, This option will disable the user account, move it to the disabled account OU, "
    Write-Output "Set the expiration day as today and remove all the membership groups, Line manager and Phones from the user profile"
    
    #Enter the username and get the user's memberships
    $User = Read-Host "Please enter the username (firstname.lastname)"

    # Define the desired OU
    $TargetOU = "OU=Disabled Users,OU=THQ,DC=,DC=local"

    #Set the experation date as today
    $ExpirationDate = Get-Date
    Set-ADAccountExpiration -Identity $User -DateTime $ExpirationDate

    # Remove the user from all groups
    $Groups = Get-ADUser -Identity $User -Properties MemberOf
    foreach ($Group in $Groups.MemberOf) {
        Remove-ADGroupMember -Identity $Group -Members $User -Confirm:$false
        Write-Output "Removed $User from group: $Group"
                                           }
    # Disable the account
    Disable-ADAccount -Identity $User
    Write-Output "Account $User has been disabled"

    # Move the user to a Disabled Users OU
    Get-ADUser $User | Move-ADObject -TargetPath $TargetOU
    Write-Output "Moved $User to $TargetOU"

    # Remove the line manager and phones 
    Set-ADUser -Identity $User -Manager $null
    Set-ADUser -Identity $User -OfficePhone $null
    Set-ADUser -Identity $User -MobilePhone $null

    # Output confirmation 
    Write-Output "Line manager and telephone numbers have been removed for user: $User"
}

#(User-5) Function to Create User account
function CreateUserAccount {
#Enter user details
$Messages = @()
$Firstname = Read-Host "Enter user's first name"
$Lastname = Read-Host "Enter user's last name"
$Department = Read-Host "Enter user's department"
$JobTitle = Read-Host "Enter user's title"
$Manager  = Read-Host "Enter user's line manager"
$Password = Read-Host "Enter user's password"
$UserType = Read-Host "Is this user Full-time or Contractor? (Enter FT or CO)"
$UserName = "$Firstname.$Lastname"
$FullName = "$Firstname $Lastname"
$UPN = "domain.com"

$FullTimeGroups = @("Group Example 1", "Group Example 2")
$ContractorGroups = @("Group Example 3", "Group Example 4")


#Check if the user is already exists
if (Get-ADUser -Filter {SamAccountName -eq $UserName}) {
    $Message = "The user '$UserName' already exists."
    $Messages += [PSCustomObject]@{
        UserName = $UserName
        Message = $Message
                                 }
                                                      } 

#Create the accout
else {
    $SecurePassword = ConvertTo-SecureString $Password -AsPlainText -Force

    New-ADUser `
        -GivenName $Firstname `
        -Surname $Lastname `
        -DisplayName "$Firstname $Lastname" `
        -Name $UserName `
        -SamAccountName $UserName `
        -UserPrincipalName "$UserName@$UPN" `
        -Department $Department `
        -Title $JobTitle `
        -City 'Chicago' `
        -Office 'THQ Office' `
        -Description $JobTitle `
        -StreetAddress 'Main Street, THQ Office ' `
        -Path 'OU=Users,OU=Accounts,OU=Domain,OU=THQ,DC=Example,DC=local' `
        -AccountPassword $SecurePassword `
        -Enabled $True `
        -POBox '00000' `
        -PostalCode '00000' `
        -Company 'Example company'
        Set-ADUser -Identity $UserName -Country "AE"


        # Add user to groups based on type
        if ($UserType -eq "FT") {
            foreach ($Group in $FullTimeGroups) {
                Add-ADGroupMember -Identity $Group -Members $UserName
                Write-Output "Added $UserName to Full-time group: $Group"
            }
        }
        elseif ($UserType -eq "CO") {
            foreach ($Group in $ContractorGroups) {
                Add-ADGroupMember -Identity $Group -Members $UserName
                Write-Output "Added $UserName to Contractor group: $Group"
            }
              $ExpirationDate = Read-Host "Enter expiration date for this contractor (MM/DD/YYYY)"
              Set-ADAccountExpiration -Identity $UserName -Date (Get-Date $ExpirationDate)

        }
 


    $Message = "User '$UserName' created successfully."
    $Messages += [PSCustomObject]@{
        UserName = $UserName
        Message = $Message
                                }
}

# Output messages
$Messages | Format-Table -AutoSize

}

#(User-6) Function to update user expiration date
function UpdateExpDate{
    $User = Read-Host = "Please enter the user name"
    $NewDate = Read-Host "Enter the new date (Should be in the following format dd/mm/yyyy)"
    Set-ADAccountExpiration -Identity $User -DateTime $NewDate
    Get-ADUser -Identity $User -Properties * |  Select-Object SamAccountName, AccountExpirationDate

    }


#(Groups-1) Function to view users in a group
function View-GroupUsers {
    $Group = Read-Host "Please enter the Group name"
    $OutputPath = "D:\Group's user - IT team\$Group-Users.csv"
    $GroupMembers = Get-ADGroupMember -Identity $Group | Select-Object Name, SamAccountName
    $GroupMembers
    $GroupMembers | Export-Csv -Path $OutputPath -NoTypeInformation
    Write-Host "Group members exported to: $OutputPath"
            }

#(Computer-1) Function do disable the computer account
function Disable-ComputerAccount {
    $DisabledOU = "OU=Disabled Computers,OU=Comain,OU=THQ,DC=Example,DC=local"
    Write-Output "Please be careful, This script will disable the computer accound and move it to the Disabld computer OU"
	$Computer = Read-Host "Please enter the computer name"
	Disable-ADAccount -Identity $Computer$
	Write-Output "The laptop $Computer has been disabled"
	Get-ADComputer $Computer | Move-ADObject -TargetPath $DisabledOU
	Write-Output "The laptop $Computer has been moved to disabled OU"
}




# Main menu
$choice = Read-Host "Please choose an option: (1) User (2) Groups (3) Computer"

if ($choice -eq '1') {
    Write-Output "You chose Users:"
    $userChoice = Read-Host "Choose an option: (1) Show user's details (2) Add user to a group (3) Remove user from a group (4) Disable user (5)Create user (6) Update Expiration date"

    switch ($userChoice) {
        '1' {Show-UserDetails}
        '2' {Add-UserToGroup }
        '3' {Remove-UserFromGroup }
        '4' {Disable-UserAccount }
        '5' {CreateUserAccount}
	    '6' {UpdateExpDate}
             default { Write-Host "Invalid option." }
    }
} 

elseif ($choice -eq '2') {
    Write-Output "You chose Groups:"
    $GroupChoice = Read-Host "Choose an option:                             (1) View and export group's users"

    switch ($GroupChoice) {
        '1' {View-GroupUsers }
        default { Write-Host "Invalid option." }
    }
} 

elseif ($choice -eq '3') {
    Write-Output "You chose Computers:"
    $ComputerChoice = Read-Host "Choose an option:  (1) Disable computers"
    switch ($ComputerChoice) {
        '1' {Disable-ComputerAccount}
        default { Write-Host "Invalid option." }
    }
} 


else {
    Write-Host "Invalid choice. Please run the script again."
}