# --- CORE FUNCTION: Executes the Netsh command ---
function Execute-Netsh {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Command
    )
    
    # Since UAC is off and you are running as Admin, execute directly
    # We use cmd /c to ensure netsh runs correctly, even though we're in PowerShell
    Write-Host "-> Executing: $Command" -ForegroundColor DarkGray
    cmd /c "$Command"
    
    # Best practice: Flush DNS after any change
    ipconfig /flushdns | Out-Null
}
# --- MENU OPTION 1: Check Adapters for IP and DHCP Info ---
function Check-Adapters {
    Write-Host "`n-- Listing out IP Interfaces along with their DHCP and IP address information --" -ForegroundColor Cyan
    
    # Command to show current adapters with IP and DHCP info
    $VerifyCmd = "netsh interface ipv4 show addresses"
    cmd /c "$VerifyCmd"

}

# --- MENU OPTION 2: Set Adapter to change DNS ---
function Set-Adapter {
    Write-Host "`n-- Please input the name of the adapter you wish to change. (Case Sensitive) --" -ForegroundColor Cyan
    
     # Read the user's input
    $script:AdapterName = Read-Host "Enter your adapter name without quotes. Ex. Ethernet 3 "

    Write-Host "`n-- You have selected $AdapterName"

}



# --- MENU OPTION 3: Set Cloudflare DNS ---
function Set-Cloudflare {
    Write-Host "`n-- Setting DNS to Cloudflare (1.1.1.1 / 1.0.0.1) --" -ForegroundColor Yellow

    # Set Primary DNS
    $PrimaryCmd = "netsh interface ipv4 set dnsservers name=`"$AdapterName`" static 1.1.1.1 primary"
    Execute-Netsh -Command $PrimaryCmd

    # Set Secondary DNS
    $SecondaryCmd = "netsh interface ipv4 add dnsservers name=`"$AdapterName`" 1.0.0.1 index=2"
    Execute-Netsh -Command $SecondaryCmd
    
    Write-Host "DNS switch complete." -ForegroundColor Green
}

# --- MENU OPTION 4: Set Google DNS ---
function Set-Google { 
Write-Host "`n-- Setting DNS to Google (8.8.8.8 / 8.8.4.4) --" -ForegroundColor Yellow

    # Set Primary DNS
    $PrimaryCmd = "netsh interface ipv4 set dnsservers name=`"$AdapterName`" static 8.8.8.8 primary"
    Execute-Netsh -Command $PrimaryCmd

    # Set Secondary DNS
    $SecondaryCmd = "netsh interface ipv4 add dnsservers name=`"$AdapterName`" 8.8.4.4 index=2"
    Execute-Netsh -Command $SecondaryCmd
    
    Write-Host "DNS switch complete." -ForegroundColor Green

}


# --- MENU OPTION 5: Set Automatic (DHCP) DNS ---
function Set-Automatic {
    Write-Host "`n-- Setting DNS to Automatic (DHCP) --" -ForegroundColor Yellow

    # Command to revert to DHCP
    $DhcpCmd = "netsh interface ipv4 set dnsservers name=`"$AdapterName`" source=dhcp"
    Execute-Netsh -Command $DhcpCmd
    
    Write-Host "DNS switch complete." -ForegroundColor Green
}

# --- MENU OPTION 6: Verify Current Settings ---
function Verify-Settings {
    Write-Host "`n-- Current DNS Settings for $AdapterName --" -ForegroundColor Cyan
    
    # Command to show current DNS servers
    $VerifyCmd = "netsh interface ipv4 show dnsservers name=`"$AdapterName`""
    cmd /c "$VerifyCmd"
}




# --- MAIN LOOP FOR THE INTERACTIVE MENU ---
do {
    Write-Host "`n==============================================" -ForegroundColor DarkYellow
    Write-Host "      DNS FLIPPER MENU ($AdapterName)      " -ForegroundColor DarkYellow
    Write-Host "==============================================" -ForegroundColor DarkYellow
    Write-Host "1) Check Adapters for IP and DHCP Info"
    Write-Host "2  Select Adapter to change DNS settings"
    Write-Host "3) Set DNS to Cloudflare (1.1.1.1 / 1.0.0.1 )"
    Write-Host "4) Set DNS to Google (8.8.8.8 / 8.8.4.4 ) "
    Write-Host "5) Set DNS to Automatic (DHCP)"
    Write-Host "6) Verify Current DNS Settings"
    Write-Host "Q) Quit"
    Write-Host "----------------------------------------------"
    
    # Read the user's input
    $Choice = Read-Host "Enter your choice"
    
    switch ($Choice) {
        "1" { Check-Adapters }
        "2" { Set-Adapter }
        "3" { Set-Cloudflare }
        "4" { Set-Google }
        "5" { Set-Automatic }
        "6" { Verify-Settings }
        "Q" { break }
        "q" { break }
        default { Write-Host "Invalid choice. Please try again." -ForegroundColor Red }
    }
    
    # Pause until the user presses a key to continue
    if ($Choice -ne "Q" -and $Choice -ne "q") {
        Read-Host "Press Enter to return to the menu..."
    }

} while ($Choice -ne "Q" -and $Choice -ne "q")

Write-Host "Exiting DNS Flipper. Goodbye!" -ForegroundColor DarkYellow