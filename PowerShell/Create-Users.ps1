$Password = Read-Host -AsSecureString "Enter temporary password"

Import-Csv "C:\LabScripts\NewUsers.csv" | ForEach-Object {
    $Username = "$($_.FirstName).$($_.LastName)"
    $Department = $_.Department

    New-ADUser `
        -Name "$($_.FirstName) $($_.LastName)" `
        -GivenName $_.FirstName `
        -Surname $_.LastName `
        -SamAccountName $Username `
        -UserPrincipalName "$Username@Test.Lab" `
        -Department $Department `
        -Path "OU=$Department,OU=Company,DC=Test,DC=Lab" `
        -AccountPassword $Password `
        -ChangePasswordAtLogon $true `
        -Enabled $true

    Add-ADGroupMember -Identity "GG-$Department" -Members $Username
    Write-Host "Created $Username in $Department"
}