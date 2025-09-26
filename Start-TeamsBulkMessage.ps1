Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName Microsoft.VisualBasic
Add-Type -AssemblyName System.Web  # for URL encoding

function Send-TeamsMessage {
    param(
        [string[]]$Recipients,
        [string]$Message,
        [bool]$AsGroup,
        [bool]$ForceNew,
        [bool]$AutoSend
    )

    $encodedMsg = [System.Web.HttpUtility]::UrlEncode($Message)

    if ($AsGroup) {
        # Group chat deeplink
        $users = ($Recipients -join ",")
        $url   = "msteams:/l/chat/0/0?users=$users&message=$encodedMsg"
        Start-Process $url
    } else {
        # One by one
        foreach ($user in $Recipients) {
            $url = "msteams:/l/chat/0/0?users=$user&message=$encodedMsg"
            Start-Process $url
            Start-Sleep -Milliseconds 500
        }
    }

    if ($AutoSend) {
        Start-Sleep -Seconds 1
        try {
            # Bring Teams to front
            [Microsoft.VisualBasic.Interaction]::AppActivate("Microsoft Teams") | Out-Null
            Start-Sleep -Milliseconds 300
            # Hit Enter
            [System.Windows.Forms.SendKeys]::SendWait("{ENTER}")
        } catch {
            [System.Windows.Forms.MessageBox]::Show("Could not focus Teams to auto-send.","Error")
        }
    }
}

$form               = New-Object System.Windows.Forms.Form
$form.Text          = "Bulk Teams Messenger"
$form.Size          = New-Object System.Drawing.Size(420,420)
$form.StartPosition = "CenterScreen"

# Recipients
$lblUsers           = New-Object System.Windows.Forms.Label
$lblUsers.Text      = "Recipients (comma-separated UPNs):"
$lblUsers.Location  = '10,20'
$lblUsers.AutoSize  = $true
$form.Controls.Add($lblUsers)

$txtUsers           = New-Object System.Windows.Forms.TextBox
$txtUsers.Location  = '10,40'
$txtUsers.Size      = '380,20'
$form.Controls.Add($txtUsers)

# Message
$lblMsg             = New-Object System.Windows.Forms.Label
$lblMsg.Text        = "Message:"
$lblMsg.Location    = '10,80'
$lblMsg.AutoSize    = $true
$form.Controls.Add($lblMsg)

$txtMsg             = New-Object System.Windows.Forms.TextBox
$txtMsg.Location    = '10,100'
$txtMsg.Multiline   = $true
$txtMsg.ScrollBars  = "Vertical"
$txtMsg.Size        = '380,120'
$form.Controls.Add($txtMsg)

# Group vs Individual
$grpMode            = New-Object System.Windows.Forms.GroupBox
$grpMode.Text       = "Send Mode"
$grpMode.Location   = '10,230'
$grpMode.Size       = '200,70'
$form.Controls.Add($grpMode)

$rdoGroup           = New-Object System.Windows.Forms.RadioButton
$rdoGroup.Text      = "One Group Chat"
$rdoGroup.Location  = '10,20'
$rdoGroup.AutoSize  = $true
$grpMode.Controls.Add($rdoGroup)

$rdoIndiv           = New-Object System.Windows.Forms.RadioButton
$rdoIndiv.Text      = "Send Individually"
$rdoIndiv.Location  = '10,40'
$rdoIndiv.AutoSize  = $true
$rdoIndiv.Checked   = $true
$grpMode.Controls.Add($rdoIndiv)

# Options
$chkForceNew        = New-Object System.Windows.Forms.CheckBox
$chkForceNew.Text   = "Force New Conversation"
$chkForceNew.Location = '230,240'
$chkForceNew.AutoSize = $true
$form.Controls.Add($chkForceNew)

$chkAutoSend        = New-Object System.Windows.Forms.CheckBox
$chkAutoSend.Text   = "Auto-Send (simulate Enter)"
$chkAutoSend.Location = '230,270'
$chkAutoSend.AutoSize = $true
$form.Controls.Add($chkAutoSend)

# Send Button
$btnSend            = New-Object System.Windows.Forms.Button
$btnSend.Text       = "Send Messages"
$btnSend.Location   = '10,320'
$btnSend.Size       = '380,30'
$btnSend.Add_Click({
    $users = $txtUsers.Text -split ',' | ForEach-Object { $_.Trim() } | Where-Object {$_}
    $msg   = $txtMsg.Text
    $asGroup = $rdoGroup.Checked
    $force   = $chkForceNew.Checked
    $auto    = $chkAutoSend.Checked

    if ($users.Count -eq 0 -or [string]::IsNullOrWhiteSpace($msg)) {
        [System.Windows.Forms.MessageBox]::Show("Please enter recipients and a message.")
    } else {
        Send-TeamsMessage -Recipients $users -Message $msg -AsGroup:$asGroup -ForceNew:$force -AutoSend:$auto
    }
})
$form.Controls.Add($btnSend)

[void]$form.ShowDialog()
